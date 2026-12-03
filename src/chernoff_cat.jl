
struct ChernoffCat{T} <: AbstractChernoff
    ranges::Vector{Tuple{T,T}}
end

ChernoffCat() = ChernoffCat(default_ranges_cat())

cf_ranges(cc::ChernoffCat) = cc.ranges

function default_ranges_cat()
    return [
        (0.5,1.0), # 1. head width
        (0.4, 1.0), # 2. head upper height
        (0.4,1.0), # 3. head lower height
        (0.3,0.7), # 4. eyes y
        (0.3,0.5), # 5. eyes separation
        (0.05,0.2), # 6. eye width
        (0.05,0.15), # 7. eye upper height
        (0.05,0.15), # 8. eye lower height
        (0.35,0.9), # 9. pupil size
        (0.15,1.0), # 10. pupil roundness
        (0.2*π,0.35*π), # 11. ear head angle
        (0.35,0.8), # 12. ear width
        (-1.1,0.7), # 13. ear point angle
        (0.2,0.5), # 14. ear length
        (0.0,1.0), # 15. ear roundness
        (-0.1,0.1), # 16. nose y
        (0.1,0.3), # 17. nose size
        (0.1,0.4), # 18. mouth y
        (0.2,0.4), # 19. mouth angle
        (0.1,0.3), # 20. mouth width
        (0.1,0.3), # 21. mouth curvature
        (0.3,0.5), # 22. whisker length
        (0.1,0.3), # 23. whisker curvature
    ]
end

function chernoff_parts(x::AbstractVector{<:Real}, ::ChernoffCat)
    # face
    upper_face = ellipse_arc(0.0, 0.0, x[1], x[2], 0.0, π)
    lower_face = ellipse_arc(0.0, 0.0, x[1], x[3], π, 2π)
    # eyes
    eye_x = (x[5] + x[6])/2
    eye_y = x[4] * x[2]
    eye_w = x[6]
    eye_left = vcat(
        ellipse_arc(-eye_x, eye_y, eye_w, x[7], 0.0, π),
        ellipse_arc(-eye_x, eye_y, eye_w, x[8], π, 2π),
    )
    eye_right = vcat(
        ellipse_arc(eye_x, eye_y, eye_w, x[7], 0.0, π),
        ellipse_arc(eye_x, eye_y, eye_w, x[8], π, 2π),
    )
    # pupils
    pupil_h = x[9] * (x[7] + x[8])/2
    pupil_right = ellipse_arc(eye_x, eye_y, x[10]*pupil_h, pupil_h)
    pupil_left = ellipse_arc(-eye_x, eye_y, x[10]*pupil_h, pupil_h)
    # ears
    p1 = sincos(x[11] - x[12]/2)
    p2 = sincos(x[11] + x[12]/2)
    p3 = sincos(x[11] + x[13]*x[12]/2)
    ear_x_1 = x[1] * p1[2]
    ear_y_1 = x[2] * p1[1]
    ear_x_2 = x[1] * p2[2]
    ear_y_2 = x[2] * p2[1]
    ear_x_3 = x[1] * (p3[2] + x[14])
    ear_y_3 = x[2] * (p3[1] + x[14])
    ear_left = [
        (-ear_x_1, ear_y_1),
        (-ear_x_3, ear_y_3),
        (-ear_x_2, ear_y_2),
    ]
    ear_right = [
        (ear_x_1, ear_y_1),
        (ear_x_3, ear_y_3),
        (ear_x_2, ear_y_2),
    ]
    # nose
    nose_tip = (0.0, x[16])
    nose_upper = ellipse_arc(0.0, x[16], x[17], x[17], π/4, 3π/4)
    nose_lower = [(-x[17]*sqrt(2)/2,x[17]*sqrt(2)/2 + x[16]), nose_tip, (x[17]*sqrt(2)/2,x[17]*sqrt(2)/2 + x[16])]
    # mouth
    mouth_tip = (0.0,x[16]-x[18])
    mouth_vert = [nose_tip, mouth_tip]
    mouth_left = cubic_spline([
        mouth_tip,
        (0.1, x[16]-x[18]-0.1),
        (0.2, x[16]-x[18]-0.1),
        (0.3, x[16]-x[18]-0.05)
    ], 20)
    mouth_right = cubic_spline([
        mouth_tip,
        (-0.1, x[16]-x[18]-0.1),
        (-0.2, x[16]-x[18]-0.1),
        (-0.3, x[16]-x[18]-0.05)
    ], 20)
    # whiskers

    paths = [upper_face, lower_face, eye_left, eye_right, ear_left, ear_right, nose_upper, nose_lower, mouth_vert, mouth_left, mouth_right]
    fills = [pupil_left, pupil_right]
    return paths, fills
end
