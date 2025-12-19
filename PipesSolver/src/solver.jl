UP = (-1, 0)
DOWN = (1, 0)
LEFT = (0, -1)
RIGHT = (0, 1)

OPENINGS = Dict(
    # Straights
    "┃" => [UP, DOWN],
    "━" => [LEFT, RIGHT],
    # Corners
    "┏" => [DOWN, RIGHT],
    "┓" => [DOWN, LEFT],
    "┗" => [UP, RIGHT],
    "┛" => [UP, LEFT],
    # Ts
    "┣" => [UP, DOWN, RIGHT],
    "┫" => [UP, DOWN, LEFT],
    "┳" => [DOWN, LEFT, RIGHT],
    "┻" => [UP, LEFT, RIGHT],
    # Ends
    "╻" => [DOWN],
    "╹" => [UP],
    "╸" => [LEFT ],
    "╺" => [RIGHT],
    # Wall
    "X" => [],
)

include("IncrementalConnectivity.jl")
using .IncrementalConnectivity

function possible_states(symbol)
    sets = [["┃", "━"],
            ["┏", "┓", "┗", "┛"],
            ["┣","┫","┳","┻"],
            ["╻","╹","╸","╺"],
            ["X"]]

    for set in sets
        symbol in set && return set
    end
    throw(DomainError("Incorrect symbol $symbol"))
end

function issolved(states)
    return all(length(s) == 1 for s in states)
end

function possible_neighboring_states(state, dir)
    has_opening = dir in OPENINGS[state]
    opposite_dir = map(x -> -x, dir)
    return filter(key -> has_opening == (opposite_dir in OPENINGS[key]), keys(OPENINGS))
end

function possible_neighboring_states(states::Set, dir)
    return reduce(union, possible_neighboring_states(state, dir) for state in states)
end

struct States
    states::Matrix
end


function puzzle(initial_board::Matrix)
    return States(map(x -> Set(possible_states(x)), initial_board))
end

"""
    solve_all(puzzle)

Generator that yields all possible solutions for the pipe puzzle.
Returns a `Channel{States}` that can be iterated over.
"""
function solve_all(puzzle)
    Channel{States}() do channel
        stack = [(copy(puzzle.states), collect(filter(idx -> length(puzzle.states[idx]) == 1, CartesianIndices(puzzle.states))))]

        while !isempty(stack)
            (states, queue) = pop!(stack)
            !propogate_constraints!(states, queue) && continue
            !is_valid_state(states) && continue
            
            if issolved(states)
                put!(channel, States(states))
                continue
            end

            # Branch on most constrained state
            unsolved = filter(idx -> length(states[idx]) > 1, CartesianIndices(states))
            best_idx = argmin(idx -> length(states[idx]), unsolved)
            
            for choice in states[best_idx]
                new_states = copy(states)
                new_states[best_idx] = Set([choice])
                push!(stack, (new_states, [best_idx]))
            end
        end
    end
end

"""
    solve(puzzle)

Attempt to solve the pipe puzzle using a combination of constraint propagation
and iterative backtracking. Enforces connectivity constraints to ensure a single
non-cyclic component.

Returns the first solved state matrix found, or `nothing` if no solution exists.
"""
function solve(puzzle)
    for solution in solve_all(puzzle)
        return solution
    end
    return nothing
end

"""
    propogate_constraints!(states, queue)

Iteratively applies constraints to the board. If a cell is determined (has only 1 possibility),
it restricts the possibilities of its neighbors.

Returns `true` if successful, `false` if a contradiction is found.
"""
function propogate_constraints!(states, queue)
    while !isempty(queue)
        idx = pop!(queue)

        # Due to backtracking we can run into contradictions
        isempty(states[idx]) && return false
        
        current_possible = states[idx]
        
        for (neighbor_idx, dir) in neighbors(idx, states)
            existing = states[neighbor_idx]
            allowed = possible_neighboring_states(current_possible, dir)
            new_set = intersect(existing, allowed)
            
            isempty(new_set) && return false

            if length(new_set) < length(existing)
                states[neighbor_idx] = new_set
                push!(queue, neighbor_idx)
            end
        end
    end
    return true
end

function neighbors(idx, states)
    rows, cols = size(states)
    return [(CartesianIndex(mod1(idx[1] + dir[1], rows), mod1(idx[2] + dir[2], cols)), dir) 
            for dir in [UP, DOWN, LEFT, RIGHT]]
end

function is_valid_state(states)
    any(isempty, states) && return false
    
    total_pipes = count(idx -> states[idx] != Set(["X"]), CartesianIndices(states))
    connectivity = Connectivity(length(states), total_pipes)
    lin = LinearIndices(states)
    fixed_nodes = filter(idx -> length(states[idx]) == 1, CartesianIndices(states))
    for idx in fixed_nodes
        s = first(states[idx])
        s == "X" && continue

        for (neighbor_idx, dir) in neighbors(idx, states)
            i = lin[idx]
            j = lin[neighbor_idx]

            i > j && continue # avoid duplicating the same connection
            
            # Check if neighbor is determined and not a wall
            if length(states[neighbor_idx]) == 1
                s_neighbor = first(states[neighbor_idx])
                s_neighbor == "X" && continue
                
                # Check connection: both must have openings facing each other
                # Note: opposite_dir = (-dir[1], -dir[2])
                has_opening = dir in OPENINGS[s]
                neighbor_has_opening = (-dir[1], -dir[2]) in OPENINGS[s_neighbor]

                has_opening != neighbor_has_opening && return false
                !has_opening && continue
                
                !valid_connection(connectivity, i, j) && return false
                combine!(connectivity, i, j)
            end
        end
    end
    
    return true
end