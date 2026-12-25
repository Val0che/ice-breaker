"""Allège un personnage KayKit : garde seulement les animations et les accessoires utiles.
Lancer : python3 outils/allege_personnage.py Knight.glb personnages/chevalier.glb
         python3 outils/allege_personnage.py Mage.glb personnages/magicienne.glb Spellcast_Shoot
         python3 outils/allege_personnage.py Barbarian.glb personnages/montagnard.glb 2H_Melee_Attack_Chop
Le dernier mot est le geste d'attaque à garder."""
import json, struct, sys

ANIMATIONS = {"Idle", "Cheer", "Running_A", sys.argv[3] if len(sys.argv) > 3 else "1H_Melee_Attack_Chop"}
ACCESSOIRES_RETIRES = {"1H_Sword_Offhand", "Badge_Shield", "Rectangle_Shield", "Spike_Shield", "2H_Sword",
    "Spellbook", "Spellbook_open", "1H_Wand", "1H_Axe_Offhand", "Barbarian_Round_Shield", "1H_Axe", "Mug"}

d = open(sys.argv[1], "rb").read()
n = struct.unpack("<I", d[12:16])[0]
j = json.loads(d[20:20 + n])
binaire = d[20 + n + 8:]

j["animations"] = [a for a in j["animations"] if a["name"] in ANIMATIONS]
for noeud in j["nodes"]:
    if noeud.get("name") in ACCESSOIRES_RETIRES:
        noeud.pop("mesh", None)

# On renumérote tout ce qui sert encore, et on jette le reste.
meshes = sorted({x["mesh"] for x in j["nodes"] if "mesh" in x})
j["meshes"] = [j["meshes"][m] for m in meshes]
for noeud in j["nodes"]:
    if "mesh" in noeud:
        noeud["mesh"] = meshes.index(noeud["mesh"])

accesseurs = []
def garde(i):
    if i not in accesseurs:
        accesseurs.append(i)
    return accesseurs.index(i)

for m in j["meshes"]:
    for p in m["primitives"]:
        p["attributes"] = {k: garde(v) for k, v in p["attributes"].items()}
        if "indices" in p:
            p["indices"] = garde(p["indices"])
for s in j.get("skins", []):
    if "inverseBindMatrices" in s:
        s["inverseBindMatrices"] = garde(s["inverseBindMatrices"])
for a in j["animations"]:
    for s in a["samplers"]:
        s["input"], s["output"] = garde(s["input"]), garde(s["output"])
j["accessors"] = [j["accessors"][i] for i in accesseurs]

vues, sortie = [], bytearray()
def garde_vue(i):
    for k, (ancien, _) in enumerate(vues):
        if ancien == i:
            return k
    v = dict(j["bufferViews"][i])
    debut = v.get("byteOffset", 0)
    while len(sortie) % 4:
        sortie.append(0)
    v["byteOffset"] = len(sortie)
    sortie.extend(binaire[debut:debut + v["byteLength"]])
    vues.append((i, v))
    return len(vues) - 1

for a in j["accessors"]:
    if "bufferView" in a:
        a["bufferView"] = garde_vue(a["bufferView"])
for i in j.get("images", []):
    if "bufferView" in i:
        i["bufferView"] = garde_vue(i["bufferView"])
j["bufferViews"] = [v for _, v in vues]
while len(sortie) % 4:
    sortie.append(0)
j["buffers"] = [{"byteLength": len(sortie)}]
texte = json.dumps(j, separators=(",", ":")).encode()
texte += b" " * (-len(texte) % 4)
with open(sys.argv[2], "wb") as f:
    f.write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(texte) + 8 + len(sortie)))
    f.write(struct.pack("<I4s", len(texte), b"JSON") + texte)
    f.write(struct.pack("<I4s", len(sortie), b"BIN\0") + sortie)
print("%d Ko -> %d Ko" % (len(d) // 1024, (28 + len(texte) + len(sortie)) // 1024))
