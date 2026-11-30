{-# LANGUAGE PartialTypeSignatures #-}
module AnnotatedConstraintNotForgotten where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Data.String (String)
import Text.Show (Show(show))

foo :: (Eq a, _) => a -> String
foo x = show x


data Foo = Foo deriving Show


-- Foo doesn't implement Eq, so `foo Foo` should fail. This is to
-- verify that the final type of foo didn't forget about the annotated
-- `Eq a` constraint.
test :: String
test = foo Foo
