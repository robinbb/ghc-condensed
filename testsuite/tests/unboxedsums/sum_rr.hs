
module Example where

import GHC.Exts

data Wat (a :: TYPE (SumRep '[BoxedRep Lifted, IntRep])) = Wat a
