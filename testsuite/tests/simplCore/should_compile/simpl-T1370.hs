
-- See #1370
-- THis made GHC 6.6 diverge!

module ShouldCompile where

import Data.Eq (Eq)
import Data.Ord (Ord)

newtype T = V T deriving(Eq,Ord)
