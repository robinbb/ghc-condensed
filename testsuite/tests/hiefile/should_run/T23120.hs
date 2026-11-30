{-# LANGUAGE GHC2021 #-}

module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Function (($), (.))
import Control.Monad (mapM_)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (print)
import Prelude (error)

import TestUtils
import qualified Data.Map.Strict as Map
import Data.Either
import Data.Maybe
import GHC.Plugins (nameOccName, occNameString)

f :: Int -> Int -> Bool
f x = (x ==)
      -- ^ point

point :: (Int,Int)
point = (23,10)

main = do
  (df, hf) <- readTestHie "T23120.hie"
  let ast = fromMaybe (error "nothing") $ selectPoint hf point
      idents = sourcedNodeIdents $ sourcedNodeInfo ast
      names = rights $ Map.keys idents
  mapM_ (print . occNameString . nameOccName) names
