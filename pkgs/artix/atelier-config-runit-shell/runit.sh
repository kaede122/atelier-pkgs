# Atelier Runit compatibility wrappers for Bash and Zsh.
# Loaded by the generic shell.d hooks in atelier-config-shell and
# atelier-config-zsh. Only define wrappers on a Runit system.

if [ -d /etc/runit ] && command -v sv >/dev/null 2>&1; then
    # Runit-compatible service controls (systemctl-style convenience wrapper).
    systemctl() {
        local action="${1:-}"
        local service="${2:-}"
        local sv_avail="/etc/runit/sv"
        local sv_active="/run/runit/service"
        local sv_default="/etc/runit/runsvdir/default"

        if [[ -z "$action" || "$action" == "list" || "$action" == "list-units" ]]; then
            if [[ -d "$sv_active" ]]; then
                sudo sv status "$sv_active"/*
            else
                echo "Direktori layanan aktif tidak tersedia: $sv_active"
            fi
            return
        fi

        if [[ "$action" != "list-unit-files" && "$action" != "avail" && -z "$service" ]]; then
            echo "Penggunaan: systemctl [start|stop|restart|reload|status|enable|disable|list|avail] <layanan>"
            return 2
        fi

        case "$action" in
            start)   sudo sv up "$sv_active/$service" ;;
            stop)    sudo sv down "$sv_active/$service" ;;
            restart)
                sudo sv down "$sv_active/$service" || true
                sudo sv up "$sv_active/$service"
                ;;
            reload)  sudo sv hup "$sv_active/$service" ;;
            status)  sudo sv status "$sv_active/$service" ;;
            enable)
                if [[ -d "$sv_avail/$service" ]]; then
                    sudo mkdir -p "$sv_default" "$sv_active"
                    sudo ln -sfn "$sv_avail/$service" "$sv_default/$service"
                    sudo ln -sfn "$sv_avail/$service" "$sv_active/$service"
                    echo "Layanan $service diaktifkan."
                else
                    echo "Error: Layanan '$service' tidak ditemukan di $sv_avail" >&2
                    return 1
                fi
                ;;
            disable)
                sudo rm -f "$sv_default/$service" "$sv_active/$service"
                echo "Layanan $service dinonaktifkan."
                ;;
            list-unit-files|avail)
                echo "=== Semua Layanan Tersedia ($sv_avail) ==="
                if [[ -d "$sv_avail" ]]; then
                    find "$sv_avail" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
                fi
                ;;
            *)
                echo "Penggunaan: systemctl [start|stop|restart|reload|status|enable|disable|list|avail] <layanan>" >&2
                return 2
                ;;
        esac
    }

    # Journalctl-style shortcut for Runit logs and the kernel ring buffer.
    journalctl() {
        local service="${1:-}"
        if [[ -z "$service" ]]; then
            sudo dmesg | tail -n 50
        elif [[ -f "/var/log/$service/current" ]]; then
            sudo tail -f "/var/log/$service/current"
        elif [[ -f "/var/log/$service.log" ]]; then
            sudo tail -f "/var/log/$service.log"
        else
            echo "Log untuk '$service' tidak ditemukan di /var/log/. Periksa direktori log layanan."
        fi
    }
fi
