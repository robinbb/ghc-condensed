module Foo.SpecHook where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Test.Hspec

hook :: SpecWith String -> SpecWith Int
hook = mapSubject show
