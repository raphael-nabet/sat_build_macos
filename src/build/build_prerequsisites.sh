#!/bin/sh

build_prerequisite() { 
    prepare=1

    if [ "$FRESH" -eq 0 ]; then
        "$SALOME_WORKSPACE"/SAT/sat prepare "$SALOME_VERSION" -p "$1"
        recovery_error "Prepare $1 prerequisite failed"
        "$SALOME_WORKSPACE"/SAT/sat compile "$SALOME_VERSION" -p "$1" --clean_all
        recovery_error "Compile $1 prerequisite failed"
        return 0
    fi

    if [ -d "$SALOME_WORKSPACE"/"$INSTALLATION_FOLDER"/SOURCES/"$1" ] || [ $PREPARE -eq 0 ]; then
        echo "No need to prepare"
    else
        "$SALOME_WORKSPACE"/SAT/sat prepare "$SALOME_VERSION" -p "$1"
        prepare=0
    fi

    "$SALOME_WORKSPACE"/SAT/sat compile "$SALOME_VERSION" -p "$1"

    if [ $? -ne 0 ] && [ "$prepare" -eq 1 ] && [ $PREPARE -eq 1 ]; then
        "$SALOME_WORKSPACE"/SAT/sat prepare "$SALOME_VERSION" -p "$1" 
        recovery_error "Prepare $1 prerequisite failed"
        "$SALOME_WORKSPACE"/SAT/sat compile "$SALOME_VERSION" -p "$1"
    fi

    recovery_error "Compile $1 prerequisite failed"
}

build_prerequisites_with_children() {
    "$SALOME_WORKSPACE"/SAT/sat compile "$SALOME_VERSION" -p "$1" \
        --show --with_children > /tmp/output.txt 2> /dev/null

    grep 'Not installed' /tmp/output.txt | cut -d " " -f 3 > /tmp/packages.txt \
        2> /dev/null
    grep 'Already installed' /tmp/output.txt | cut -d " " -f 3 >> /tmp/packages.txt \
        2> /dev/null

    len=$(grep -c ^ /tmp/packages.txt)
    list_packages=$(tr '\n' ',' < /tmp/packages.txt)
    build_prerequisite "$1,$list_packages"
}

build_all_prerequisites() {
    "$SALOME_WORKSPACE"/SAT/sat compile "$SALOME_VERSION" --show \
        > /tmp/output.txt 2> /dev/null

    grep 'Not installed' /tmp/output.txt | cut -d " " -f 3 > /tmp/failed-packages.txt \
        2> /dev/null

    len=$(grep -c ^ /tmp/failed-packages.txt)
    list_packages=$(tr '\n' ',' < /tmp/failed-packages.txt)
    build_prerequisite "$list_packages"
#    i=0
#    while read -u 3 package; do
#        build_prerequisite "$package" 
#
#        i=$(($i + 1))
#        if [ $PROGRESS_BAR -eq 0 ]; then
#            draw_progress_bar "$i" "$len"
#        fi
#
#        if [ $INTERACTIVE -eq 0 ] && [ "$i" -ne "$len"  ]; then
#            while true; do
#                read -p "Do you want to continue ? (y/n) : " choice
#                case "$choice" in
#                    [yY]) break ;;
#                    [nN]) exit 0 ;;
#                    *) echo 'Ínvalid input' ;;
#                esac
#            done
#        fi
#    done 3< /tmp/failed-packages.txt
}
