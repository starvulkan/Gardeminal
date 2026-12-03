# plant states
sprout_colors=$(cat <<'EOF'
a 0;0;0
b 11;112;0
c 15;150;0
d 146;93;65
EOF
)

wilted_colors=$(cat <<'EOF'
a 0;0;0
b 120;96;79
c 97;81;30
d 118;99;41
EOF
)

dead_colors=$(cat <<'EOF'
a 0;0;0
b 71;56;46
c 88;88;88
d 97;81;30
e 118;99;41
EOF
)

# aloe vera
aloe_young_colors=$(cat <<'EOF'
a 0;0;0
b 68;191;30
c 50;165;15
EOF
)

aloe_grown_colors=$(cat <<'EOF'
a 0;0;0
b 68;191;30
c 50;165;15
d 49;90;0
e 43;144;12
EOF
)

# cactus
cactus_young_colors=$(cat <<'EOF'
b 36;36;36
c 53;128;0
d 59;142;0
e 109;167;69
EOF
)

cactus_grown_colors=$(cat <<'EOF'
a 0;0;0
b 53;128;0
c 59;142;0
d 109;167;69
EOF
)

cactus_flowers_colors=$(cat <<'EOF'
a 0;0;0
b 53;128;0
c 59;142;0
d 109;167;69
e 154;0;149
f 180;0;175
EOF
)

# palm tree
palm_young_colors=$(cat <<'EOF'
a 0;0;0
b 61;122;0
c 45;90;0
d 113;152;75
e 154;85;47
f 180;111;74
g 231;157;117
h 36;36;36
EOF
)

palm_grown_colors=$(cat <<'EOF'
a 0;0;0
b 61;122;0
c 45;90;0
d 180;111;74
e 113;152;75
f 154;85;47
g 231;157;117
EOF
)

palm_coconuts_colors=$(cat <<'EOF'
a 0;0;0
b 61;122;0
c 45;90;0
d 180;111;74
e 113;152;75
f 154;85;47
g 94;33;0
h 231;157;117
i 131;55;13
EOF
)

# rose
rose_young_colors=$(cat <<'EOF'
a 0;0;0
b 208;29;29
c 214;25;25
d 201;30;30
e 137;0;0
f 193;21;21
EOF
)

rose_grown_colors=$(cat <<'EOF'
b 246;0;0
c 118;0;0
d 47;19;19
e 244;106;106
EOF
)

# sunflower
sunflower_young_colors=$(cat <<'EOF'
a 0;0;0
b 186;114;0
c 255;180;0
d 255;169;30
e 255;157;0
f 255;163;15
g 81;53;15
h 107;69;19
EOF
)

sunflower_grown_colors=$(cat <<'EOF'
a 0;0;0
b 186;114;0
c 255;180;0
d 255;157;0
e 69;40;0
f 81;53;15
EOF
)

# plots
empty_plot_colors=$(cat <<'EOF'
b 174;110;81
c 120;120;120
d 176;174;174
EOF
)

dry_plot_colors=$(cat <<'EOF'
b 143;86;59
c 217;160;102
d 155;173;183
EOF
)

wet_plot_colors=$(cat <<'EOF'
b 143;86;59
c 102;57;49
d 155;173;183
EOF
)

# other misc. assets
seedbag_aloe_colors=$(cat <<'EOF'
a 0;0;0
b 81;55;12
c 88;199;61
d 83;255;0
EOF
)

seedbag_cactus_colors=$(cat <<'EOF'
a 0;0;0
b 81;55;12
c 10;163;0
d 162;29;171
EOF
)

seedbag_palm_colors=$(cat <<'EOF'
a 0;0;0
b 81;55;12
c 58;178;0
d 133;65;0
EOF
)

seedbag_rose_colors=$(cat <<'EOF'
a 0;0;0
b 81;55;12
c 255;43;90
d 79;0;17
EOF
)

seedbag_sunflower_colors=$(cat <<'EOF'
a 0;0;0
b 81;55;12
c 255;180;0
d 43;37;22
EOF
)

coin_colors=$(cat <<'EOF'
a 0;0;0
b 249;82;128   
c 250;177;52   
d 254;124;98   
e 250;176;54   
f 254;139;86  
g 252;91;124  
h 253;102;124   
i 254;150;78   
j 252;87;128   
k 254;148;77   
l 253;102;121   
m 250;82;127   
n 254;146;80   
o 252;103;120   
p 250;121;97   
q 252;101;123   
r 250;114;101   
s 251;110;108   
t 250;89;121   
u 250;108;108   
v 250;104;110  
w 250;113;104   
x 250;111;105   
y 254;130;93   
z 252;100;123   
A 249;144;79   
B 250;114;102   
C 252;94;123   
D 251;111;106   
E 250;134;87  
F 250;141;82   
G 253;131;93 
H 250;154;72  
I 252;92;125
EOF
)

watering_can_colors=$(cat <<'EOF'
a 0;0;0
b 124;124;124
c 86;86;86
d 97;156;94
e 120;156;118
f 0;255;255
g 0;210;255
h 108;157;105
i 139;159;86
EOF
)

water_drop_colors=$(cat <<'EOF'
b 0;131;255
c 0;199;255
d 0;47;92
EOF
)

shovel_colors=$(cat <<'EOF'
a 0;0;0
b 122;122;122
c 107;52;0
d 112;112;112
e 91;116;94
f 131;131;131
EOF
)

sun_colors=$(cat <<'EOF'
b 255;180;0
c 255;214;0
d 255;191;0
e 255;169;0
f 255;225;0
g 255;157;0
EOF
)

moon_colors=$(cat <<'EOF'
b 154;154;154
c 133;133;133
d 118;118;118
e 135;135;135
f 144;143;143
EOF
)

