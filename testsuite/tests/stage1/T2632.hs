-- #2632

module MkData where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

op :: Num v => v -> v -> v
op a b = a + b

decl1 :: Q [Dec]
decl1 = [d| func = 0 `op` 3 |]

decl2 :: Q [Dec]
decl2 = [d| op x y = x
            func = 0 `op` 3 |]

