{-# LANGUAGE ViewPatterns #-}

module T26331a where

import Data.Bool (Bool(True))
import Data.Char (Char)
import Data.Int (Int)
import Prelude (error)

pair :: forall a. Bool -> a -> forall b. b -> (a,b)
pair _ _ = error "urk"

f :: Int -> ((Int,Bool),(Int,Char))
f (pair True -> x) = (x True, x 'c')  -- (x :: forall b. b -> (Int,b))
