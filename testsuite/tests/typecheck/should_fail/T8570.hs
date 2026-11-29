{-# LANGUAGE GHC2021 #-}
module T8570 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T8570a (Image(filepath), logo)
import T8570b (Field(Image))

foo = let Image {filepath = x} = logo in x

