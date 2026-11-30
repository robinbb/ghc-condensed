module SpecHook where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Test.Hspec

hook :: SpecWith Int -> Spec
hook = before (return 23)
