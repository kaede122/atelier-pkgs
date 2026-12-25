# Atelier Runit compatibility wrappers for Fish.
# Loaded by the generic fish.d hook in atelier-config-fish.
# Only define wrappers on a Runit system.

if test -d /etc/runit; and type -q sv
    function systemctl
        set -l action ''
        set -l service ''
        if set -q argv[1]
            set action $argv[1]
        end
        if set -q argv[2]
            set service $argv[2]
        end
        set -l sv_avail /etc/runit/sv
        set -l sv_active /run/runit/service
        set -l sv_default /etc/runit/runsvdir/default

        if test -z "$action"; or test "$action" = list; or test "$action" = list-units
            if test -d "$sv_active"
                sudo sv status "$sv_active"/*
            else
                echo "Direktori layanan aktif tidak tersedia: $sv_active"
            end
            return
        end

        if test "$action" != list-unit-files; and test "$action" != avail; and test -z "$service"
            echo "Penggunaan: systemctl [start|stop|restart|reload|status|enable|disable|list|avail] <layanan>"
            return 2
        end

        switch "$action"
            case start
                sudo sv up "$sv_active/$service"
            case stop
                sudo sv down "$sv_active/$service"
            case restart
                sudo sv down "$sv_active/$service"; or true
                sudo sv up "$sv_active/$service"
            case reload
                sudo sv hup "$sv_active/$service"
            case status
                sudo sv status "$sv_active/$service"
            case enable
                if test -d "$sv_avail/$service"
                    sudo mkdir -p "$sv_default" "$sv_active"
                    sudo ln -sfn "$sv_avail/$service" "$sv_default/$service"
                    sudo ln -sfn "$sv_avail/$service" "$sv_active/$service"
                    echo "Layanan $service diaktifkan."
                else
                    echo "Error: Layanan '$service' tidak ditemukan di $sv_avail" >&2
                    return 1
                end
            case disable
                sudo rm -f "$sv_default/$service" "$sv_active/$service"
                echo "Layanan $service dinonaktifkan."
            case list-unit-files avail
                echo "=== Semua Layanan Tersedia ($sv_avail) ==="
                if test -d "$sv_avail"
                    find "$sv_avail" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
                end
            case '*'
                echo "Penggunaan: systemctl [start|stop|restart|reload|status|enable|disable|list|avail] <layanan>" >&2
                return 2
        end
    end

    function journalctl
        set -l service ''
        if set -q argv[1]
            set service $argv[1]
        end
        if test -z "$service"
            sudo dmesg | tail -n 50
        else if test -f "/var/log/$service/current"
            sudo tail -f "/var/log/$service/current"
        else if test -f "/var/log/$service.log"
            sudo tail -f "/var/log/$service.log"
        else
            echo "Log untuk '$service' tidak ditemukan di /var/log/. Periksa direktori log layanan."
        end
    end
end
