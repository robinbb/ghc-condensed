-- !!! Re-exporting qualified module.
module M  where

import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)

import Prelude ()   -- Forces the import to come from Mod136_A
import Mod136_A

x = zipWith5

