{-# LANGUAGE FunctionalDependencies #-}

module Main where

import Control.Monad ((>>))

import Data.Maybe (Maybe(Just, Nothing))
import System.IO (print)
import Prelude (error)

class Foo a b | a -> b where
    foo :: a -> Maybe b
    foo x = Nothing

    bar :: a -> b

instance Foo (Maybe a) a where
    bar (Just x) = x
    bar _ = error "bar: unexpected argument"


main = do { print (foo (Just 'x'))
          ; print (bar (Just 'y')) }
