# Copyright (c) 2026 <Otacilio 'Minho' Neto> and contributors
# This file is part of Riccati.jl, distributed under the MIT License.
# See the LICENSE file in the project root for details.

# AUXILIARY DATATYPES ---------------------------------------------------------------------
struct Weights{TWx<:MatrixOrReal,TWu<:MatrixOrReal,TWz<:MatrixOrReal,TWf<:MatrixOrReal}
    Wx::TWx
    Wu::TWu
    Wz::TWz
    Wf::TWf
end

struct Dynamics{TA<:MatrixOrReal,TB<:MatrixOrReal}
    A::TA
    B::TB
end

struct Bounds{Txl<:VectorOrReal,Txu<:VectorOrReal,Tul<:VectorOrReal,Tuu<:VectorOrReal}
    x_lb::Txl
    x_ub::Txu
    u_lb::Tul
    u_ub::Tuu
end

struct Constraints{THx<:MatrixOrReal,THu<:MatrixOrReal,Th<:VectorOrReal}
    Hx::THx
    Hu::THu
    h::Th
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
    TWGT<:Weights,TDYN<:Dynamics,TBND<:Bounds,TCNS<:Constraints,TSOL<:RiccatiSolution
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
function RiccatiProblem(N::Int, Nx::Int, Nu::Int)
    return RiccatiProblem(
        false,
        N,
        Nx,
        Nu,
        Weights(0, 0, 0, 0),
        Dynamics(0, 0),
        Bounds(-Inf, Inf, -Inf, Inf),
        Constraints(zeros(0, 0), zeros(0, 0), zeros(0)),
        RiccatiSolution(zeros(Nx, N+1), zeros(Nu, N), zeros(0, 0), 1.0),
    )
end
