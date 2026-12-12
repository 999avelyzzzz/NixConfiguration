      # ---- container -------------------------------------------------------
      # Starts, stops, restarts, and lists podman containers.
      # Works even when the container is stopped (only the service is needed).
      # Restart recreates the container using the updated *.nix definition.
      container() {
        local cmd="${1:-status}"
        [[ $# -gt 0 ]] && shift

        case "$cmd" in
          status|ls|list)         _ct_status "${1:-}" ;;
          start|on|up)            _ct_action start "${1:-}" ;;
          stop|off|down|poweroff) _ct_action stop "${1:-}" ;;
          restart|reboot)         _ct_action restart "${1:-}" ;;
          logs|log)               _ct_logs "$@" ;;
          start-all|up-all)       _ct_all start ;;
          stop-all|down-all)      _ct_all stop ;;
          restart-all|reboot-all) _ct_all restart ;;
          help|-h|--help)         _ct_usage ;;
          *)                      _ct_status "$cmd" ;;
        esac
      }

      _ct_usage() {
        echo "usage: container <command> [name]"
        echo
        echo "  status | ls            status of all containers (default)"
        echo "  start   <name>         start"
        echo "  stop    <name>         stop"
        echo "  restart <name>         restart and recreate with the new *.nix"
        echo "  logs    <name> [-f]    container logs"
        echo "  start-all              start all"
        echo "  stop-all               stop all"
        echo "  restart-all            restart all"
        echo
        echo "name also accepts a starting prefix: container start immich"
      }

      # list of podman services (networks are not containers)
      _ct_units() {
        systemctl list-unit-files --no-legend --plain 'podman-*.service' 2>/dev/null \
          | awk '{print $1}' \
          | grep -Ev '^podman-(network-|auto-update|prune|clean-transient|restart|kube|service)' \
          | sort
      }

      # name -> exact unit (podman-<name>.service or -root)
      _ct_unit_of() {
        local name="$1" u
        for u in "podman-$name.service" "podman-$name-root.service"; do
          if systemctl cat -- "$u" >/dev/null 2>&1; then
            echo "$u"
            return 0
          fi
        done
        return 1
      }

      # name -> unique unit starting with that name
      _ct_match() {
        local prefix="$1" u n hits=()
        while read -r u; do
          [[ -z "$u" ]] && continue
          n="${u#podman-}"
          n="${n%.service}"
          [[ "$n" == "$prefix"* ]] && hits+=("$u")
        done < <(_ct_units)
        [[ ${#hits[@]} -eq 1 ]] || return 1
        echo "${hits[0]}"
      }

      # sets CT_UNIT and CT_NAME. 0 = found, 1 = does not exist, 2 = empty name
      _ct_target() {
        local input="$1"
        CT_UNIT=""
        CT_NAME="${input%.service}"
        CT_NAME="${CT_NAME#podman-}"
        [[ -z "$CT_NAME" ]] && return 2

        CT_UNIT=$(_ct_unit_of "$CT_NAME") || CT_UNIT=""
        if [[ -z "$CT_UNIT" ]]; then
          CT_UNIT=$(_ct_match "$CT_NAME") || CT_UNIT=""
          if [[ -n "$CT_UNIT" ]]; then
            CT_NAME="${CT_UNIT#podman-}"
            CT_NAME="${CT_NAME%.service}"
          fi
        fi
        if [[ -n "$CT_UNIT" ]]; then
          return 0
        fi
        # manually created container, without a systemd service
        sudo podman ps -a --format '{{.Names}}' 2>/dev/null | grep -qx -- "$CT_NAME" || return 1
        return 0
      }

      _ct_state() {
        case "$(systemctl is-active -- "$1" 2>/dev/null)" in
          active)     echo "running" ;;
          activating) echo "starting" ;;
          failed)     echo "failed" ;;
          *)          echo "stopped" ;;
        esac
      }

      _ct_status() {
        local filter="${1:-}" unit name
        printf '%-26s %-8s %s\n' "NAME" "STATE" "SERVICE"
        while read -r unit; do
          [[ -z "$unit" ]] && continue
          name="${unit#podman-}"
          name="${name%.service}"
          if [[ -n "$filter" && "$name" != "$filter"* ]]; then
            continue
          fi
          printf '%-26s %-8s %s\n' "$name" "$(_ct_state "$unit")" "$unit"
        done < <(_ct_units)
      }

      _ct_action() {
        local verb="$1" input="${2:-}"
        if [[ -z "$input" ]]; then
          echo "error: missing container name" >&2
          echo "example: container $verb immich-server" >&2
          return 2
        fi

        _ct_target "$input"
        case $? in
          0) ;;
          2) echo "error: invalid name" >&2; return 2 ;;
          *) echo "container not found: $input" >&2
             echo "use: container status" >&2
             return 1 ;;
        esac

        if [[ -n "$CT_UNIT" ]]; then
          echo "==> systemctl $verb $CT_UNIT"
          sudo systemctl "$verb" "$CT_UNIT" || return $?
        else
          echo "==> podman $verb $CT_NAME"
          sudo podman "$verb" "$CT_NAME" || return $?
        fi

        if [[ "$verb" != "stop" && -n "$CT_UNIT" ]]; then
          systemctl is-active --quiet "$CT_UNIT" 2>/dev/null \
            || echo "    warning: $CT_UNIT does not appear to be active" >&2
        fi
        return 0
      }

      _ct_logs() {
        local input="${1:-}"
        if [[ -z "$input" ]]; then
          echo "usage: container logs <name> [-f]" >&2
          return 2
        fi
        shift
        _ct_target "$input" \
          || { echo "container not found: $input" >&2; return 1; }
        sudo podman logs --tail 200 "$@" "$CT_NAME"
      }

      _ct_all() {
        local verb="$1" unit state
        while read -r unit; do
          [[ -z "$unit" ]] && continue
          state=$(systemctl is-active -- "$unit" 2>/dev/null)
          case "$verb" in
            start) [[ "$state" == "active" ]] && continue ;;
            stop)  [[ "$state" == "active" ]] || continue ;;
          esac
          echo "==> systemctl $verb $unit"
          sudo systemctl "$verb" "$unit" || true
        done < <(_ct_units)
      }
      # ---- end container ---------------------------------------------------
