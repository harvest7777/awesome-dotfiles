function cpr --description 'Compile main.cpp with g++-15 and run it on input.txt'
    g++-15 -std=c++17 -O2 -Wall main.cpp -o main && ./main < input.txt
end
