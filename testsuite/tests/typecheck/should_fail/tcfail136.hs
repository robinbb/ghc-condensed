-- Kind error message test

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

type IntMap a = [a]

data SymDict a = SymDict {idcounter:: Int, itot::IntMap a}

data SymTable = SymTable {  dict::SymDict   }
