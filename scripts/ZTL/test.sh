# ============================================================
# 0. Setup
# ============================================================

mkdir -p ~/zettel_test
cd ~/zettel_test
rm -rf ztl_repo
mkdir ztl_repo
cd ztl_repo

# Initialize repository
ztl-init

# Verify structure
ls
ls files
cat index.txt tags.txt file-tags.txt taglist.txt links.txt

# ============================================================
# 1. Create test files
# ============================================================

echo "Alpha note"   > alpha.txt
echo "Beta note"    > beta.txt
echo "Gamma note"   > gamma.txt

# ============================================================
# 2. Add files
# ============================================================

ztl-add alpha.txt "Alpha Title" math,logic
ztl-add beta.txt  "Beta Title"  math
ztl-add gamma.txt "Gamma Title"

# Capture UUIDs
UUID_ALPHA=$(grep "Alpha Title" index.txt | awk -F' \\| ' '{print $3}')
UUID_BETA=$(grep "Beta Title" index.txt | awk -F' \\| ' '{print $3}')
UUID_GAMMA=$(grep "Gamma Title" index.txt | awk -F' \\| ' '{print $3}')

echo $UUID_ALPHA
echo $UUID_BETA
echo $UUID_GAMMA

ztl-rm $UUID_ALPHA
ztl-rm $UUID_BETA
ztl-rm $UUID_GAMMA
# ============================================================
# 3. Verify files/ invariants
# ============================================================

ls files
ls files | grep "$UUID_ALPHA"
stat alpha.txt
stat files/$UUID_ALPHA.*

# ============================================================
# 4. Tag operations
# ============================================================

# Add new tag to vocabulary
ztl-add-tag philosophy

# Tag files
ztl-tag $UUID_GAMMA philosophy
ztl-tag $UUID_ALPHA philosophy

# Verify forward index
cat file-tags.txt

# Verify reverse index
cat tags.txt

# ============================================================
# 5. Untag single file
# ============================================================

ztl-untag $UUID_ALPHA philosophy

grep "^$UUID_ALPHA:" file-tags.txt
grep "^philosophy:" tags.txt

# ============================================================
# 6. Rename tag globally
# ============================================================

ztl-rename-tag math mathematics

grep "^mathematics:" tags.txt
grep "math" tags.txt
grep "math" file-tags.txt

# ============================================================
# 7. Remove tag globally
# ============================================================

ztl-rm-tag philosophy

grep "philosophy" tags.txt
grep "philosophy" file-tags.txt
grep "philosophy" taglist.txt

# ============================================================
# 8. Linking
# ============================================================

ztl-link $UUID_ALPHA $UUID_BETA
ztl-link $UUID_ALPHA $UUID_GAMMA
ztl-link $UUID_BETA  $UUID_GAMMA

cat links.txt

# ============================================================
# 9. Unlink
# ============================================================

ztl-unlink $UUID_ALPHA $UUID_GAMMA

grep "^$UUID_ALPHA:" links.txt

# ============================================================
# 10. Rename title
# ============================================================

ztl-name $UUID_ALPHA "Alpha Renamed Title"

grep "$UUID_ALPHA" index.txt

# ============================================================
# 11. Move source file and clean
# ============================================================

mkdir moved
mv alpha.txt moved/

ztl-clean

grep "$UUID_ALPHA" index.txt
ls files | grep "$UUID_ALPHA"

# ============================================================
# 12. Delete source file and clean
# ============================================================

rm beta.txt

ztl-clean <<EOF
y
EOF

grep "$UUID_BETA" index.txt
grep "$UUID_BETA" tags.txt
grep "$UUID_BETA" file-tags.txt
grep "$UUID_BETA" links.txt

# ============================================================
# 13. Remove file explicitly
# ============================================================

ztl-rm $UUID_GAMMA

grep "$UUID_GAMMA" index.txt
grep "$UUID_GAMMA" tags.txt
grep "$UUID_GAMMA" file-tags.txt
grep "$UUID_GAMMA" links.txt
ls files | grep "$UUID_GAMMA"

# ============================================================
# 14. Dry run clean
# ============================================================

ztl-clean --dry-run

# ============================================================
# 15. Final consistency checks
# ============================================================

echo "Index:"
cat index.txt

echo "Tags:"
cat tags.txt

echo "File-Tags:"
cat file-tags.txt

echo "Taglist:"
cat taglist.txt

echo "Links:"
cat links.txt

