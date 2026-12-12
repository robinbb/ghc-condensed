{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module T11959Lib (Vec2(Nil,(:>)), data (:>)) where

import Data.Maybe (Maybe(Just, Nothing))
import Prelude (error)
import qualified Data.List.NonEmpty as NE

newtype Vec2 a = Vec2 {unvec2 :: [a]}

pattern Nil :: Vec2 a
pattern Nil = Vec2 []

pattern (:>) x xs <- ((\ys -> case NE.nonEmpty (unvec2 ys) of { Just ne -> (NE.head ne, Vec2 (NE.tail ne)); Nothing -> error "(:>): empty vector" }) -> (x,xs))
  where
    (:>) x xs = Vec2 (x:unvec2 xs)
