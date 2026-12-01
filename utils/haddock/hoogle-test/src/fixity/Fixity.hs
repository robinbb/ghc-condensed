{-# LANGUAGE Haskell2010 #-}
module Fixity where


import Prelude

(+++), (***), (///) :: a -> a -> a
(+++) = undefined
(***) = undefined
(///) = undefined


infix 6 +++
infixl 7 ***
infixr 8 ///
