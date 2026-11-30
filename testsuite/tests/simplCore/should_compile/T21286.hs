{-# OPTIONS_GHC -fspecialise-aggressively #-}

module T21286 where
import Prelude (fromInteger)
import Data.Int (Int)
import T21286a

x = f (3::Int)
