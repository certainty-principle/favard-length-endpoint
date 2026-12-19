import LogN

-- Inspect exported statements without notation or hidden instance arguments.
set_option pp.fullNames true
set_option pp.explicit true
set_option pp.universes true
set_option pp.notation false
set_option pp.proofs true

#check Favard.Endpoint.four_corner_log26
#check Favard.Endpoint.manuscript_log26
#check Favard.Endpoint.favard_log26
#check Favard.Endpoint.manuscript_log2589
#check Favard.Endpoint.favard_log2589
#check Favard.Endpoint.manuscript_epsilon
#check Favard.Endpoint.favard_epsilon
#check Favard.Endpoint.directional_tail_real
#check Favard.Endpoint.projection_integrable
#check Favard.Endpoint.stage_projection_compact
#check Favard.Endpoint.stage_projection_finite
#check Favard.Endpoint.stage_projection_lower
#check Favard.Endpoint.stage_angular
#check Favard.Endpoint.manuscriptFavard_pos
#check FourCorner.log26
#check FourCorner.little_o
#check FourCorner.ratio_tends_to_zero
