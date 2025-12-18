using PipesSolver
using Test
using DelimitedFiles

# Include utils to get read_puzzle
include("../scripts/utils.jl")

@testset "PipesSolver.jl" begin
    include("test_incremental_connectivity.jl")

    function count_independent_states(states)
        return prod(BigInt, length(s) for s in states)
    end

    @testset "Solvability" begin
        @testset "Small Puzzle (Wrapped)" begin
            puz = read_puzzle("data/small.csv", true)
            solved = solve(puz)
            @test count_independent_states(solved.states) == 1
        end

        @testset "Medium Puzzle (Wrapped)" begin
            puz = read_puzzle("data/medium.csv", true)
            solved = solve(puz)
            @test count_independent_states(solved.states) == 1
        end

        @testset "Daily Puzzle (Wrapped)" begin
            puz = read_puzzle("data/daily.csv", true)
            solved = solve(puz)
            @test count_independent_states(solved.states) == 1
        end
    end
end
