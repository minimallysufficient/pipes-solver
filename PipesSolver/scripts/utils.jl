using DelimitedFiles
using PipesSolver

function read_puzzle(path, wrapped=true)
    vals = readdlm(path, Int)
    nrow = ncol = isqrt(length(vals))
    mat = reshape(vals, nrow, ncol)

    lookup = Dict(1 => "╺",
                  2 => "╹",
                  3 => "┗",
                  4 => "╸",
                  5 => "━",
                  6 => "┛",
                  7 => "┻",
                  8 => "╻",
                  9 => "┏",
                  10 => "┃",
                  11 => "┣",
                  12 => "┓",
                  13 => "┳",
                  14 => "┫")

    mat = map(x -> lookup[x], mat)

    if wrapped
        full = fill("X", size(mat, 1) + 2, size(mat, 2) + 2)
        full[2:end-1, 2:end-1] = mat
        mat = full
    end

    return puzzle(mat)
 end

 function count_independent_states(states)
    return prod(BigInt, length(s) for s in states)
end