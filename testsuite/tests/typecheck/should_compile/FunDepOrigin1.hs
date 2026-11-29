{-# LANGUAGE FunctionalDependencies #-}

module FunDepOrigin1 where

import Data.Maybe (Maybe(Nothing))
import Data.Bool (Bool(False, True))

class C a b | a -> b where
  op :: a -> b -> b

foo :: C Bool (Maybe a) => x -> Maybe a
foo _ = op True Nothing

bar :: C Bool [a] => x -> [a]
bar _ = op False []
