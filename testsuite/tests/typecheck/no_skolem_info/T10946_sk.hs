{-# LANGUAGE TemplateHaskell #-}

module Bug where

import Prelude (undefined, type (~))

m :: a -> a
m x = $$([||_||])
