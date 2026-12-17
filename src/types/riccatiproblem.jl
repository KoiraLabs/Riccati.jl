# Copyright (c) 2026 <Otacilio 'Minho' Neto> and contributors
# This file is part of Riccati.jl, distributed under the MIT License.
# See the LICENSE file in the project root for details.

# AUXILIARY DATATYPES ---------------------------------------------------------------------
struct Weights{T<:AbstractFloat, M<:AbstractMatrix{T}}
    Wx::M
    Wu::M
    Wz::M
    Wf::M
end

struct Dynamics{T<:AbstractFloat, M<:AbstractMatrix{T}}
    A::M
    B::M
end

struct Bounds{T<:AbstractFloat, V<:AbstractVector{T}}
    x_lb::V
    x_ub::V
    u_lb::V
    u_ub::V
end

struct Constraints{T<:AbstractFloat, M<:AbstractMatrix{T}, V<:AbstractVector{T}}
    Hx::M
    Hu::M
    h::V
end

# MAIN DATATYPE ---------------------------------------------------------------------------
"""
    AbstractRiccatiProblem

An abstract type for subtyping optimization problems handled by Riccati.
"""
abstract type AbstractRiccatiProblem end

"""
    RiccatiProblem(N, Nx, Nu)

Creates an instance of an N-horizon linear-quadratic optimal control problem
    
    min. sum(x[n]'Wx*x[n] + u[n]'Wu*u[n] + 2x[n]'Wz*u[n]) + x[N]'Wf*x[N]
    s.t. x[n+1] = A*x[n] + B*u[n] + w[n], x[0] = x0,
         x_lb <= x[n] <= x_ub,
         u_lb <= u[n] <= u_ub,
         Hx*x[n] + Hu*u[n] - h <= 0.

The problem data must be load after creating the instance using

    ocp = RiccatiProblem(N, Nx, Nu)
    set_objective!(OCP, Wx, Wu, Wz, Wf)
    set_dynamics!(OCP, A, B)
    set_bounds!(OCP, :x, x_lb, x_ub)    # optional
    set_bounds!(OCP, :u, u_lb, u_ub)    # optional
    set_constraints!(OCP, Hx, Hu, h)    # optional

Use the function `solve!(ocp; x0, w)` to solve the problem and `x,u,nu = ocp.sol` to 
retrieve the solution. In a receding-horizon loop, use `u[:,t] = ocp.sol.u[:,1]`.
"""
struct RiccatiProblem{
    TWGT<:Weights,
    TDYN<:Dynamics,
    TBND<:Bounds,
    TCNS<:Constraints,
    TSOL<:RiccatiSolution
} <: AbstractRiccatiProblem
    # Problem data
    isSolved::Bool
    N::Int
    Nx::Int
    Nu::Int
    weights::TWGT
    dynamics::TDYN
    bounds::TBND
    constraints::TCNS
    # Solution data
    sol::TSOL
end

# CONSTRUCTORS
function RiccatiProblem(N::Int, Nx::Int, Nu::Int, ::Type{T}=Float64) where {T}
    weights = Weights(zeros(T,Nx,Nx), zeros(T,Nu,Nu), zeros(T,Nx,Nu), zeros(T,Nx,Nx))
    dynamics = Dynamics(zeros(T,Nx,Nx), zeros(T,Nx,Nu))
    bounds = Bounds(fill(T(-Inf),Nx), fill(T(Inf),Nx), fill(T(-Inf),Nu), fill(T(Inf),Nu))
    constr = Constraints(zeros(T,0,0), zeros(T,0,0), zeros(T,0))
    sol = RiccatiSolution(zeros(T,Nx,N+1), zeros(T,Nu,N), zeros(T,0,0), T(1.0))

    return RiccatiProblem(false, N, Nx, Nu, weights, dynamics, bounds, constr, sol)
end

# DISPLAY
function Base.show(io::IO, ::AbstractRiccatiProblem)
    return print(io, "RiccatiProblem")
end