cat << 'EOF'
#batch 2
#start INSERT INTO archive VALUES
#del_start DELETE FROM live WHERE id IN (
#del_sep |
#del_end );--done
1 (1,'a')
2 (2,'b')
3 (3,'c')
EOF
