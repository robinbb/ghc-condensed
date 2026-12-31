{-# LANGUAGE TemplateHaskell #-}

module Bug where

import Prelude

m :: a -> a
m x = $$([||_||])
