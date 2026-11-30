{-# LANGUAGE TemplateHaskell #-}

module Bug where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined, type (~))

m :: a -> a
m x = $$([||_||])
