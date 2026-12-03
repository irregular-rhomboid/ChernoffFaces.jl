using GLMakie
using ChernoffFaces

chernoff(rand(18))

begin
    fig = Figure(size=(700,700))
    for i in 1:4, j in 1:4
        ax = Axis(fig[i,j])
        x = rand(23)
        chernoff!(ax, x, ChernoffCat())
    end
    fig
end

chernoff(rand(23), ChernoffCat())
