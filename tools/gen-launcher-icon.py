#!/usr/bin/env python3
"""Gera o icone do lancador do Saxum.

    python3 tools/gen-launcher-icon.py \
      > files/usr/share/icons/hicolor/scalable/apps/org.saxum.launcher.svg

Parametros do desenho ficam no topo. Nao edite o SVG a mao: ele tem 384
caminhos gerados, e qualquer ajuste vira menos trabalho aqui do que la.
"""
import math

RO, RI   = 58, 32    # raios externo e interno do anel  (espessura 26)
MARGIN   = 8         # folga transparente entre anel e miolo
W        = 20        # largura da faixa que corta o anel
ANGLE    = 45        # graus, sentido horario a partir do topo
SEGS     = 192       # resolucao do degrade

# Matizes com luminosidade percebida equalizada. O arco-iris HSL cru tem o
# amarelo-verde estridente e o magenta saturado demais.
ANCHORS = [(0,'#FF3B30'),(42,'#FF9500'),(78,'#F0B400'),(140,'#34C759'),
           (188,'#00C2B8'),(228,'#0A84FF'),(276,'#5E5CE6'),(318,'#BF5AF2'),
           (350,'#FF2D92'),(360,'#FF3B30')]

def _rgb(h): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def hue(d):
    d %= 360
    for i in range(len(ANCHORS) - 1):
        a, ca = ANCHORS[i]; b, cb = ANCHORS[i + 1]
        if a <= d <= b:
            t = (d - a) / (b - a) if b > a else 0
            return '#%02X%02X%02X' % tuple(
                round(x + (y - x) * t) for x, y in zip(_rgb(ca), _rgb(cb)))
    return ANCHORS[0][1]

RAD = math.radians(-90 + ANGLE)
UX, UY = math.cos(RAD), math.sin(RAD)
VX, VY = -UY, UX

def slot(cx=64, cy=64):
    t0, t1, h = -(RO + 8), RO + 8, W / 2
    pts = [(t0*UX + h*VX, t0*UY + h*VY), (t0*UX - h*VX, t0*UY - h*VY),
           (t1*UX - h*VX, t1*UY - h*VY), (t1*UX + h*VX, t1*UY + h*VY)]
    return ' '.join(f'{"M" if i == 0 else "L"}{cx+x:.2f} {cy+y:.2f}'
                    for i, (x, y) in enumerate(pts)) + 'Z'

def ring(cx=64, cy=64, st=-90):
    out, s = [], 360 / SEGS
    for i in range(SEGS):
        a1 = math.radians(st + i*s); a2 = math.radians(st + (i+1)*s + 0.3)
        out.append(
            f'<path fill="{hue(i*s)}" d="M{cx+RO*math.cos(a1):.2f} {cy+RO*math.sin(a1):.2f}'
            f'A{RO} {RO} 0 0 1 {cx+RO*math.cos(a2):.2f} {cy+RO*math.sin(a2):.2f}'
            f'L{cx+RI*math.cos(a2):.2f} {cy+RI*math.sin(a2):.2f}'
            f'A{RI} {RI} 0 0 0 {cx+RI*math.cos(a1):.2f} {cy+RI*math.sin(a1):.2f}Z"/>')
    return ''.join(out)

def disc(cx=64, cy=64, st=-90):
    r, out, s = RI - MARGIN, [], 360 / SEGS
    for i in range(SEGS):
        a1 = math.radians(st + i*s); a2 = math.radians(st + (i+1)*s + 0.3)
        out.append(
            f'<path fill="{hue(i*s)}" d="M{cx} {cy}'
            f'L{cx+r*math.cos(a1):.2f} {cy+r*math.sin(a1):.2f}'
            f'A{r} {r} 0 0 1 {cx+r*math.cos(a2):.2f} {cy+r*math.sin(a2):.2f}Z"/>')
    return ''.join(out)

print(f'''<?xml version="1.0" encoding="UTF-8"?>
<!-- Lancador do Saxum. GERADO por tools/gen-launcher-icon.py — nao edite.
     Anel {RI}-{RO} e miolo r={RI-MARGIN}, na mesma varredura conica de matiz,
     separados por margem de {MARGIN}. Faixa de {W} a {ANGLE} graus atravessa o
     circulo e secciona SO o anel — o miolo fica fora da mascara.
     Margem e corte sao transparentes: o painel aparece atraves deles,
     em tema claro ou escuro. -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <mask id="cut" maskUnits="userSpaceOnUse" x="0" y="0" width="128" height="128">
    <rect width="128" height="128" fill="#fff"/>
    <path d="{slot()}" fill="#000"/>
  </mask>
  <g mask="url(#cut)">{ring()}</g>
  {disc()}
</svg>''')
