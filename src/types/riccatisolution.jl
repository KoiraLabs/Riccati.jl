# Copyright (c) 2026 <Otacilio 'Minho' Neto> and contributors
# This file is part of Riccati.jl, distributed under the MIT License.
# See the LICENSE file in the project root for details.

"""
    AbstractRiccatiSolution

An abstract type for subtyping RiccatiSolution objects.
"""
abstract type AbstractRiccatiSolution end

struct RiccatiSolution{T<:AbstractMatrix, Tκ<:Real} <: AbstractRiccatiSolution
    x::T
    u::T
    nu::T
    κ::Tκ
end