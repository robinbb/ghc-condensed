
module T19883 where

import GHC.Types
import Prelude hiding (Eq, Num, fromInteger, (==))

class Eq (a :: TYPE r) where
  (==) :: a -> a -> Bool

class Num (a :: TYPE r) where
  fromInteger :: Prelude.Integer -> a

roundDef :: forall (a :: TYPE IntRep) . (Eq a, Num a) => a -> ()
roundDef 0 = ()
roundDef _ = error "roundDef: unexpected argument"
