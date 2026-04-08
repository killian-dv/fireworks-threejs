uniform sampler2D uTexture;

void main() {
  float textureAlpha = texture2D(uTexture, gl_PointCoord).r;

  gl_FragColor = vec4(1.0, 0.0, 1.0, textureAlpha);

  #include <tonemapping_fragment>
  #include <colorspace_fragment>
}