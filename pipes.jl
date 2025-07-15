UP = (-1, 0)
DOWN = (1, 0)
LEFT = (0, -1)
RIGHT = (0, 1)

OPENINGS = Dict(
    # Straights
    "║" => [UP, DOWN],
    "═" => [LEFT, RIGHT],
    # Corners
    "╔" => [DOWN, RIGHT],
    "╗" => [DOWN, LEFT],
    "╚" => [UP, RIGHT],
    "╝" => [UP, LEFT],
    # Ts
    "╠" => [UP, DOWN, RIGHT],
    "╣" => [UP, DOWN, LEFT],
    "╦" => [DOWN, LEFT, RIGHT],
    "╩" => [UP, LEFT, RIGHT],
    # Ends
    "╥" => [DOWN],
    "╨" => [UP],
    "╡" => [LEFT ],
    "╞" => [RIGHT],
    # Wall
    "X" => [],
)

# TODO: Write a function which captures this from the web
initial_board = [
    "X" "X" "X" "X" "X" "X";
    "X" "╥" "╥" "╥" "╥" "X";
    "X" "║" "╣" "╔" "║" "X";
    "X" "╣" "╣" "╣" "╔" "X";
    "X" "╔" "╥" "╔" "╥" "X";
    "X" "X" "X" "X" "X" "X";
]

function possible_states(symbol)
    sets = [["║", "═"],
            ["╔", "╗", "╚", "╝"],
            ["╠","╣","╦","╩"],
            ["╥","╨","╡","╞"],
            ["X"]]

    for set in sets
        if symbol in set
            return set
        end
    end
    throw(DomainError("Incorrect symbol $symbol"))
end

function issolved(puzzle)
    return all(map(x -> length(x), states) .== 1)
end

function possible_neighbors(state, dir)
    has_opening = dir in OPENINGS[state]
    opposite_dir = map(x -> -x, dir)
    return filter(key -> has_opening == (opposite_dir in OPENINGS[key]), keys(OPENINGS))
end

function solve(initial_board)
    states = map(x -> Set(possible_states(x)), initial_board)

    queue = []

    # Generalize this so that it works without wall states
    # TODO: Interesting side question: how many puzzles can you solve without backtracking: instrument this
    for idx in CartesianIndices(states)
        if length(states[idx]) == 1
            push!(queue, idx)
        end
    end
    
    while length(queue) > 0
        println(map(x -> length(x), states))
        idx = pop!(queue)
        for dir in [UP, DOWN, LEFT, RIGHT]
            neighbor_idx = CartesianIndex(idx.I .+ dir)
            if !checkbounds(Bool, states, neighbor_idx)
                continue
            end
            existing = states[neighbor_idx]
            new = reduce(union, possible_neighbors(state, dir) for state in states[idx])
            new = intersect(new, existing)
            if length(new) < length(existing)
                states[neighbor_idx] = new
                push!(queue, neighbor_idx)
            end
        end
    end
end
