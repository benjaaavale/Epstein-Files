shader_type spatial;

uniform vec3 color_oro : source_color = vec3(0.98, 0.76, 0.22);
uniform vec3 color_sombra : source_color = vec3(0.36, 0.21, 0.03);
uniform float metalico : hint_range(0.0, 1.0) = 0.65;
uniform float rugosidad : hint_range(0.1, 1.0) = 0.34;
uniform float relieve_martillado : hint_range(0.0, 0.3) = 0.09;
uniform float escala_grano : hint_range(10.0, 200.0) = 65.0;

// Ruido procedural para simular micro-relieve de oro antiguo en superficies planas
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	// Coordenadas locales/mundo para que el brillo cambie al moverse aunque la pieza sea plana
	vec3 pos_mundo = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 coord = pos_mundo.xz * escala_grano;
	
	// Perturbamos la normal con micro-ondulaciones para dispersar el brillo de la linterna
	float n1 = ruido(coord);
	float n2 = ruido(coord + vec2(3.7, 1.9));
	vec3 micro_normal = normalize(NORMAL + vec3((n1 - 0.5) * relieve_martillado, 0.0, (n2 - 0.5) * relieve_martillado));
	NORMAL = micro_normal;
	
	// Bandas de reflejo metalico basadas en posicion y angulo de vision
	float onda = sin((pos_mundo.x + pos_mundo.z) * 18.0 + dot(VIEW, NORMAL) * 4.0) * 0.5 + 0.5;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.8);
	float factor_brillo = clamp(mix(onda, 1.0, fresnel * 0.65), 0.0, 1.0);
	
	vec3 oro_final = mix(color_sombra, color_oro, factor_brillo);
	
	ALBEDO = oro_final;
	METALLIC = metalico;
	ROUGHNESS = clamp(rugosidad + (n1 - 0.5) * 0.12, 0.12, 0.6);
	SPECULAR = 0.9;
	EMISSION = oro_final * 0.10;
}