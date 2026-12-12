module T16976f where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

do  _ <- reifyType (mkName "doesn'tExist")
    return []
