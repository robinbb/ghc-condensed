{-# OPTIONS_GHC -fpedantic-bottoms #-}
-- The pedantic-bottom flag makes GHC pickier about bottoms
-- See the ticket #5587

module Main(main) where

import Prelude (fromInteger, maybe)

import Data.List (map)
import Data.Bool (Bool)
import Data.Function (id, ($))
import System.IO (print)
import Prelude (error, seq)
import qualified Data.List.NonEmpty as NE

hiddenError = error "hidden error"

main = print $ seq (maybe (error "head: empty list") NE.head (NE.nonEmpty (map (\_ -> \_ -> hiddenError) (hiddenError::[] Bool)))) id [1]

{-  See notes in #5587
f a b =  a
he = hiddenError::[Bool]
main = print $ seq (head (map f he)) id [1]


head (map f he)
= head (build (\cn. foldr (mapFB c f) n he))
= (\cn. foldr (mapFB c f) n he) (\x _ -> x) badHead
= foldr (mapFB (\x _ -> x) f) badHead he
= let go [] = badHead
       go (y:ys) = mapFB (\x _ -> x) f y (go ys)
   in go he
= let go []     = badHead
       go (y:ys) = mapFB (\x _ -> x) f y (go ys)
                 = (\x _. x) (f y) (go ys)
                 = f y
                 = \b. y
   in go he
-}
