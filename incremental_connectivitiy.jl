module IncrementalConnectivity
export IncrementalConnectivity, merge!, unmerge!, ok_to_merge


struct IncrementalConnectivity
    parents::Vector{Int}
    outgoing::Vector{Int}
end

function get_parent(data::IncrementalConnectivity, id::Int)
    while data.parents[id] != id
        id = data.parents[id]
    end
    return id
end

function merge!(data::IncrementalConnectivity, id1::Int, id2::Int)
    parent_1 = get_parent(data, id_1)
    parent_2 = get_parent(data, id_2)
    remains, merges = maxmin(parent_1, parent_2)
    data.parent[merges] = remains
    data.outgoing[remains] += data.outgoing[merges] - 2
end

function unmerge!(data::IncrementalConnectivity, id1::Int, id2::Int)
    remains, merges = maxmin(id1, id2)

    # We have to be working with only the most recent merges
    assert(data.parents[remains] == remains)
    assert(data.parents[merges] == remains)

    data.parents[merges] = merges
    data.outgoing[remains] -= outgoing[merges]- 2
end

function ok_to_merge(data::IncrementalConnectivity, id1::Int, id2::Int)
    parent_1 = get_parent(data, id_1)
    parent_2 = get_parent(data, id_2)

    parent_1 == parent_2 && return false # can't connect back on itself
    if data.outgoing[parent_1] + data.outgoing[parent_2] - 2 > 0
        # There's still space to extend the cluster
        return true
    else
        # This would result in a closed loop; but that's ok if everything would end up connected
        return all([get_parent(data, x) in [parent_1, parent_2] for x in 1:length(data.parents)])
    end
end

end
