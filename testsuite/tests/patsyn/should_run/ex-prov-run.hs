-- Pattern synonyms

{-# LANGUAGE PatternSynonyms, GADTs #-}
module Main where

import Control.Monad ((>>))

import Data.Bool (Bool(False, True), (&&))
import Data.Function (($))
import Data.Eq (Eq((==)))
import System.IO (print)
import Prelude (error)

data T a where
        MkT :: (Eq b) => a -> b -> T a

pattern P x y <- MkT x y

f :: T Bool -> Bool
f (P x y) = x && y == y
f _ = error "f: unexpected argument"

data Crazy = Crazy

instance Eq Crazy where
    _ == _ = False

main = do
    print (f $ MkT True True)
    print (f $ MkT True Crazy)
