# Copyright (c) 2026 <Otacilio 'Minho' Neto> and contributors
# This file is part of Riccati.jl, distributed under the MIT License.
# See the LICENSE file in the project root for details.

"""
    AbstractRiccatiSolution

An abstract type for subtyping RiccatiSolution objects.
"""
abstract type AbstractRiccatiSolution end

struct RiccatiSolution{Tx<:Matrix,Tu<:Matrix,Tnu<:Matrix} <: AbstractRiccatiSolution
    x::Tx
    u::Tu
    nu::Tnu
    κ::Float64
end