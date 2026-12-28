shader_type canvas_item;

instance uniform int colors : hint_range(1,5) = 1;
instance uniform vec4 color1 : source_color = vec4(1.0);
instance uniform vec4 color2 : source_color = vec4(0.0, 0.0, 0.0, 1.0);
instance uniform vec4 color3 : source_color = vec4(0.0, 0.0, 0.0, 1.0);
instance uniform vec4 color4 : source_color = vec4(0.0, 0.0, 0.0, 1.0);
instance uniform vec4 color5 : source_color = vec4(0.0, 0.0, 0.0, 1.0);
instance uniform float position : hint_range(-0.5, 0.5) = 0.0;
instance uniform float size : hint_range(0.5, 2) = 1.3;
instance uniform float angle : hint_range(0.0, 360.0) = 180.0;

void fragment() {
	float pivot = position + 0.5;
	vec2 uv = UV - pivot;
	float rotated = uv.x * cos(radians(angle)) - uv.y * sin(radians(angle)); 
	float pos = smoothstep((1.0 - size) + position, size + 0.0001 + position, rotated + pivot);
	vec4 color;
	if (colors >= 1){
		color = color1;
	}
	if (colors >= 2){
		color = mix(color1, color2, pos); 
	}
	if (colors >= 3){
		color = mix(color, color3, pos);
	}
	if (colors >= 4){
		color = mix(color, color4, pos);
	}
	if (colors >= 5){
		color = mix(color, color5, pos);
	}
	
	COLOR *= color;
}
