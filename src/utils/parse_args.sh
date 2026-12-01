#!/bin/sh

parse_arguments() {
    if [ "$#" -eq 0 ]; then
        help
        exit 1
    fi
    if [ "$1" = "package" ]; then
        shift
        while [ "$#" -gt 0 ]; do
            case "$1" in
                -d | --dmg)
                    PACKAGE_EXT=".dmg"
                    return 0
                ;;
                -t | --tar)
                    PACKAGE_EXT=".tar.gz"
                    return 0
                ;;
                *)
                    echo 'Invalid Arguments'
                    help
                    exit 1
                ;;
            esac
        done
        echo 'Invalid Arguments'
        help
        exit 1
    fi
    while [ "$#" -gt 0 ]; do
        case "$1" in
            -h | --help)
                help
                exit 1
                ;;
            -u | --update)
                UPDATE=0
                shift
                ;;
            -f | --fresh-install)
                FRESH=0
                shift
                ;;
            -t | --interactive)
                INTERACTIVE=0
                shift
                ;;
            -p | --package)
                PACKAGE=$2
                shift
                shift
                ;;
            -a | --all)
                ALL=0 
                shift
                ;;
            -d | --display)
                DISPLAY=0
                shift
                ;;
            -n | --no-prepare)
                PREPARE=0
                shift
                ;;
            -v | --virtual-env)
                VIRTUAL=0
                shift
                ;;
            -i | --init)
                INIT=0
                shift 
                ;;
            -s | --show-progress-bar)
                PROGRESS_BAR=0
                shift
                ;;
            -c | --with_children)
                CHILDREN=0
                shift
                ;;
            -w | --set-workspace)
                echo "$2" > ${SCRIPT_DIR}/workspace.txt
                export SALOME_WORKSPACE=$(cat ${SCRIPT_DIR}/workspace.txt)
                shift
                shift
                ;;
            -z | --set-version)
                echo "$2" > ${SCRIPT_DIR}/version.txt
                export VERSION=$(cat ${SCRIPT_DIR}/workspace.txt)
                export SALOME_VERSION=SALOME-${VERSION}-macOS
                shift
                shift
                ;;
            --)
                shift
                ;;
            *)
                echo 'Invalid Arguments'
                help
                exit 1
                ;;
        esac
    done
}
