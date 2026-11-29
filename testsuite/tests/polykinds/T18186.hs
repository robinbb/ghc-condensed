{-# LANGUAGE TypeFamilies #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type family F :: k -> Type
type family B (a :: k) (b :: k) :: k

main :: IO ()
main =
  \(_ :: F n) -> (undefined :: B n 1)
