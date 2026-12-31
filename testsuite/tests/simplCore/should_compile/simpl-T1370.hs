
-- See #1370
-- THis made GHC 6.6 diverge!

module ShouldCompile where

import Prelude

newtype T = V T deriving(Eq,Ord)
