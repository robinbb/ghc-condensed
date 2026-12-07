{-# LANGUAGE PatternSynonyms #-}
module Main where

import Control.Monad (Monad(return))

import T11959Lib (Vec2(..), data (:>))
import Prelude (error)

main = return ()

-- the import is the test; an unused import is an error
_n :: Vec2 a
_n = Nil
_c :: Vec2 a -> a
_c (x :> _) = x
_c _ = error "_c: unexpected argument"
