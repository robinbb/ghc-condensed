module T16976z where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

do  let str :: String
        str = "defined inside the splice"
    t <- reifyType 'str
    return []
