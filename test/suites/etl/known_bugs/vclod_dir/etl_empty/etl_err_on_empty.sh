: | ETL_EXT_ERR_ON_EMPTY=2 vclod_operation nt_kb_empty.etl-nt_kb_min 2>/dev/null && echo this shouldnt show up || echo an empty input is an error
