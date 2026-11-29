{-# LANGUAGE TemplateHaskell #-}
module Fixity where

import Prelude  -- prelude-imports: no dump; list the names by hand

class MyClass a where
    (.*.) :: a -> a -> a

f x = x

$( [d| x = undefined |] )

infixr 3 .*.
f :: Int -> Int
