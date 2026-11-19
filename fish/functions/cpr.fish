function cpr --description 'Compile main.cpp with g++-15 and run it on input.txt, in the given problem dir'
    set -l dir .
    test (count $argv) -gt 0; and set dir $argv[1]
    pushd $dir; or return
    g++-15 -std=c++17 -DLOCAL -g -O2 -Wall main.cpp -o main && ./main < input.txt
    set -l result $status
    popd
    return $result
end
