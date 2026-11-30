{-# LANGUAGE OverloadedLabels #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.OverloadedLabels (fromLabel)
import Prelude (fromInteger, fromRational, negate)
main = #foo
  where
    fromLabel = ()
