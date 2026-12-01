module Example where

import GHC.Exts

data Wat (a :: TYPE ('TupleRep '[])) = Wat a
