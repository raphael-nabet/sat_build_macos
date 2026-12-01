#!/bin/sh

export SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR"/config.sh
. "$SCRIPT_DIR"/utils/help.sh
. "$SCRIPT_DIR"/utils/error.sh
. "$SCRIPT_DIR"/utils/parse_args.sh
. "$SCRIPT_DIR"/utils/display.sh
. "$SCRIPT_DIR"/utils/progress_bar.sh
. "$SCRIPT_DIR"/build/build_prerequsisites.sh

init() {
    cd $SALOME_WORKSPACE/SAT
    git restore data/local.pyconf
    cd ..
    SAT/sat init --add_project $SALOME_WORKSPACE/SAT_SALOME/salome.pyconf
    SAT/sat prepare "$SALOME_VERSION" -p CONFIGURATION
}

setup() {
    cd "$SALOME_WORKSPACE"
    python3 -m venv .venv
    source .venv/bin/activate
    pip install distro
}

update() {
    cd "$SCRIPT_DIR"
    git pull
    cd $SALOME_WORKSPACE/SAT
    git pull
    cd $SALOME_WORKSPACE/SAT_SALOME
    git pull
}

package() {
    "$SALOME_WORKSPACE"/SAT/sat prepare "$SALOME_VERSION" -p SAMPLES
    if [ "$PACKAGE_EXT" = ".tar.gz" ]; then
        SAT/sat package "$SALOME_VERSION" -b --without_properties not_in_package:'yes'
    else
        SAT/sat package "$SALOME_VERSION" --without_properties not_in_package:'yes' --replace --no_test --icon "$SCRIPT_DIR"/salome.png -a dmg \
            --backgrounds "$SCRIPT_DIR"/salome_fond.png,"$SCRIPT_DIR"/salome_fond@2x.png,icon_size=102,app=138x218,applications=520x218 \
            --name "$SALOME_VERSION" --slim
    fi
}

main() {
    parse_arguments "$@"
    cd $SALOME_WORKSPACE
    if [ -n "$PACKAGE_EXT" ]; then
        package
        exit 0
    fi
    if [ "$UPDATE" -eq 0 ]; then
        update
    fi
    if [ "$VIRTUAL" -eq 0 ]; then
        setup
    fi
    if [ "$INIT" -eq 0 ]; then
        init
    fi
    if [ -n "$PACKAGE" ]; then
        if [ "$PACKAGE" = "fork" ]; then
            PACKAGE="GUI,SOLVERLAB,SHAPER,KERNEL,SALOMEBOOTSTRAP,GMSHPLUGIN,MEDCOUPLING,CONFIGURATION,HOMARD,YACS,YACSGEN,NETGENPLUGIN,ADAO_INTERFACE,PARAVISADDONS,COMPONENT,SHAPERSTUDY,FIELDS,SMESH,PARAVIS"
        fi
        if [ "$CHILDREN" -eq 0 ]; then
            build_prerequisites_with_children "$PACKAGE"
        else
            build_prerequisite "$PACKAGE"
        fi
    elif [ "$ALL" -eq 0 ]; then
        build_all_prerequisites
    fi
    if [ "$DISPLAY" -eq 0 ]; then
        synthesis
    fi
    exit 0
}

main "$@"
