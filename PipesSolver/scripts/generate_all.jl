using Pkg
Pkg.activate(joinpath(@__DIR__, ".."))

using PipesSolver

function generate_all(n::Int, wrapping::Bool)
    all_pipes = setdiff(keys(PipesSolver.OPENINGS), ["X"])
    
    if wrapping
        initial_board = Matrix{Set{String}}(undef, n, n)
        fill!(initial_board, Set(all_pipes))
    else
        initial_board = Matrix{Set{String}}(undef, n+2, n+2)
        fill!(initial_board, Set(["X"]))
        
        for i in 2:n+1, j in 2:n+1
            initial_board[i, j] = Set(all_pipes)
        end
    end
    
    puz = PipesSolver.States(initial_board)
    
    return sum(1 for _ in PipesSolver.solve_all(puz))
end

if abspath(PROGRAM_FILE) == @__FILE__
    n = parse(Int, ARGS[1])
    wrapping = length(ARGS) > 1 ? parse(Bool, ARGS[2]) : true    
    count = generate_all(n, wrapping)
    println("Total solutions found for $n x $n board (wrapped=$wrapping): $count")
end
