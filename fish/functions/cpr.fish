function cpr --description 'Compile main.cpp with g++-15 and run it on input.txt, in the given problem dir. Second arg false turns dbg() off.'
    set -l dir .
    set -l dbg true

    # accept: cpr | cpr DIR | cpr DIR false | cpr false
    for arg in $argv
        switch (string lower $arg)
            case true yes on 1
                set dbg true
            case false no off 0
                set dbg false
            case '*'
                set dir $arg
        end
    end

    set -l flags -std=c++17 -O2 -Wall
    test $dbg = true; and set -a flags -DLOCAL -g

    pushd $dir; or return
    echo "g++-15 $flags main.cpp -o main" >&2
    g++-15 $flags main.cpp -o main && ./main < input.txt
    set -l result $status
    popd
    return $result
end
