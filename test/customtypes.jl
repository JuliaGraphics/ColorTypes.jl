# test helpers
module CustomTypes

using ColorTypes
using ColorTypes.FixedPointNumbers

export C2, C2A, C4, AC4
export GrayF32, GrayAF32, GrayA32, StrangeGray, Cyanotype
export RGBA32, RGB48, ARGB64, RGBA64
export AnaglyphColor, CMYK, ACMYK
export YetAnotherColor1

struct C2{T <: Real} <: Color{T,2}
    c1::T
    c2::T
end

struct C2A{T} <: ColorAlpha{C2{T},T,3} # T should be <: Real
    c1::T
    c2::T
    alpha::T
end
ColorTypes.coloralpha(::Type{<:C2}) = C2A

struct C4{T <: Real} <: Color{T,4}
    c1::T
    c2::T
    c3::T
    c4::T
end
ColorTypes.eltype_default(::Type{<:C4}) = Int16

struct AC4{T <: Real} <: AlphaColor{C4{T},T,5}
    alpha::T
    c1::T
    c2::T
    c3::T
    c4::T
    AC4{T}(c1::T, c2::T, c3::T, c4::T, alpha::T=oneunit(T)) where {T} = new{T}(alpha, c1, c2, c3, c4)
end
ColorTypes.alphacolor(::Type{<:C4}) = AC4
ColorTypes.eltype_default(::Type{<:AC4}) = Int16

# not a alias of Gray{Float32}, but a distinct type
struct GrayF32 <: AbstractGray{Float32}
    val::Float32
    GrayF32(val::Float32) = new(val)
end

struct GrayAF32 <: AbstractGrayA{GrayF32, Float32}
    val::Float32
    alpha::Float32
    GrayAF32(val::Float32, alpha::Float32) = new(val, alpha)
end

struct GrayA32 <: AbstractGrayA{Gray24, N0f8}
    color::UInt32
    GrayA32(c::UInt32, ::Type{Val{true}}) = new(c)
end

struct StrangeGray{Something,T <: Integer} <: AbstractGray{Normed{T}}
    val::T
    function StrangeGray{T}(g::Normed{T,f}) where {T,f}
        f == sizeof(T) || error()
        new{:X,T}(reinterpret(g))
    end
end
ColorTypes.gray(g::StrangeGray{X,T}) where {X, T} = reinterpret(Normed{T,sizeof(T)}, g.val)

# non-gray color with a single component
struct Cyanotype{T <: Real} <: Color{T,1}
   value::T
   Cyanotype{T}(value::T) where {T} = new{T}(value)
end

function Base.convert(::Type{Cout}, c::C) where {Cout <: AbstractRGB, T, C <: Cyanotype{T}}
    r = max(1 - 1.5 * c.value, 0)
    g = 0.98 - 0.7 * c.value
    b = 0.88 - 0.5 * c.value^2
    Cout(T(r), T(g), T(b))
end

# non-parametric color
struct RGBA32 <: AbstractRGBA{RGB24, N0f8}
    color::UInt32
    RGBA32(c::UInt32, ::Type{Val{true}}) = new(c)
end
function RGBA32(r, g, b, alpha=1N0f8)
    u32 = reinterpret(UInt32, ARGB32(r, g, b, alpha))
    RGBA32((u32 << 0x8) | (u32 >> 0x18), Val{true})
end
ColorTypes.red(  c::RGBA32) = reinterpret(N0f8, (c.color >> 0x18) % UInt8)
ColorTypes.green(c::RGBA32) = reinterpret(N0f8, (c.color >> 0x10) % UInt8)
ColorTypes.blue( c::RGBA32) = reinterpret(N0f8, (c.color >> 0x08) % UInt8)
ColorTypes.alpha(c::RGBA32) = reinterpret(N0f8, c.color % UInt8)

struct RGB48 <: AbstractRGB{N0f16}
    color::UInt64
    RGB48(c::UInt64, ::Type{Val{true}}) = new(c)
end

struct ARGB64 <: AbstractARGB{RGB48, N0f16}
    color::UInt64
    ARGB64(c::UInt64, ::Type{Val{true}}) = new(c)
end
struct RGBA64 <: AbstractRGBA{RGB48, N0f16}
    color::UInt64
    RGBA64(c::UInt64, ::Type{Val{true}}) = new(c)
end

ColorTypes.alphacolor(::Type{RGB48}) = ARGB64
ColorTypes.coloralpha(::Type{RGB48}) = RGBA64

# minimal type for testing 2-component color
struct AnaglyphColor{T} <: Color{T,2} # not `TransparentGray`
    left::T
    right::T
end

# minimal type for testing 4-component color
struct CMYK{T <: Fractional} <: Color{T,4} # not `Transparent3`
    c::T
    m::T
    y::T
    k::T
    CMYK{T}(c::T, m::T, y::T, k::T) where {T} = new{T}(c, m, y, k)
end
# TODO: The following should be generated automatically
CMYK{T}(c, m, y, k) where {T} = CMYK{T}(T(c), T(m), T(y), T(k))

ColorTypes.eltype_default(::Type{<:CMYK}) = N0f8
Base.oneunit(::Type{C}) where {C <: CMYK} = (isconcretetype(C) ? C : C{N0f8})(1, 1, 1, 1)

# minimal type for testing 5-component color
struct ACMYK{T <: Fractional} <: AlphaColor{CMYK{T},T,5}
    alpha::T
    c::T
    m::T
    y::T
    k::T
    ACMYK{T}(c::T, m::T, y::T, k::T, alpha::T=oneunit(T)) where {T} = new{T}(alpha, c, m, y, k)
end
ColorTypes.alphacolor(::Type{<:CMYK}) = ACMYK
# TODO: The following should be generated automatically
ACMYK{T}(col::CMYK{T}, alpha::T=oneunit(T)) where {T} = ACMYK{T}(col.c, col.m, col.y, col.k, alpha)

# a non-parametric `Colorant` that is neither `Color` nor `TransparentColor`
struct YetAnotherColor1 <: Colorant{Bool, 1}
    val::Bool
end

end # module
