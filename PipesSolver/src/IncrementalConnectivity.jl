module IncrementalConnectivity

export Connectivity, combine!, find_set, valid_connection

struct Connectivity
    parents::Vector{Int}
    ranks::Vector{Int}
    open_ends::Vector{Int} # Tracks number of unused connections in component
    size::Vector{Int}      # Number of nodes in component
    total_nodes::Int       # Total number of nodes that must be in the single component
end

function Connectivity(n::Int, total::Int)
    return Connectivity(collect(1:n), zeros(Int, n), zeros(Int, n), ones(Int, n), total)
end

function Base.copy(c::Connectivity)
    return Connectivity(copy(c.parents), copy(c.ranks), copy(c.open_ends), copy(c.size), c.total_nodes)
end

function find_set(c::Connectivity, i::Int)
    if c.parents[i] != i
        c.parents[i] = find_set(c, c.parents[i])
    end
    return c.parents[i]
end

function combine!(c::Connectivity, i::Int, j::Int)
    @assert valid_connection(c, i, j)

    root_i = find_set(c, i)
    root_j = find_set(c, j)

    if root_i == root_j
        # Cycle creation within same component
        c.open_ends[root_i] -= 2
        return
    end

    if c.ranks[root_i] < c.ranks[root_j]
        root_i, root_j = root_j, root_i
    end
    c.parents[root_j] = root_i
    c.size[root_i] += c.size[root_j]
    c.open_ends[root_i] += c.open_ends[root_j]
    # We consumed 2 ports (one from each side) to make this connection
    c.open_ends[root_i] -= 2 
        
    if c.ranks[root_i] == c.ranks[root_j]
        c.ranks[root_i] += 1
    end
end

# Check if connecting node i and node j is valid per the puzzle rules: no cycles and one single component
function valid_connection(c::Connectivity, i::Int, j::Int)
    root_i = find_set(c, i)
    root_j = find_set(c, j)

    # Creating a cycle.
    # Creating a cycle.
    # Allowed ONLY if this cycle completes the single component
    root_i == root_j && return c.size[root_i] == c.total_nodes

    # Prematurely closing a loop
    new_open_ends = c.open_ends[root_i] + c.open_ends[root_j] - 2
    new_open_ends == 0 && return c.size[root_i] + c.size[root_j] == c.total_nodes
    
    return true
end

end # module
