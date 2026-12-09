{-# LANGUAGE OverloadedRecordDot #-}

module Main where

import Control.Monad ((>>), (>>=))
import GHC.Records (getField)
import Prelude (fromInteger)

import Data.List ((++))
import Data.Maybe (maybe)
import Data.Bool (Bool)
import Data.Function (id, ($))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (putStr, putStrLn)
import Prelude (error)

import TestUtils
import Data.Foldable

-- regression test for https://gitlab.haskell.org/ghc/ghc/-/issues/23492
data PartialFieldSelector
  = NoFields
  | PartialField { a :: Bool }
--                 ^
--                 1

f :: PartialFieldSelector -> Bool
f NoFields = error "f: NoFields"
f x = a x
--    ^
--    2

g :: PartialFieldSelector -> Bool
g NoFields = error "g: NoFields"
g x = x.a
--    ^^^
--    345

p1, p2, p3, p4, p5 :: (Int,Int)
p1 = (24,20)
p2 = (30,7)
p3 = (36,7)
p4 = (36,8)
p5 = (36,9)

selectPoint' :: HieFile -> (Int,Int) -> HieAST Int
selectPoint' hf loc =
  maybe (error "point not found") id $ selectPoint hf loc

main = do
  (df, hf) <- readTestHie "T23492.hie"
  forM_ [p1,p2,p3,p4,p5] $ \point -> do
    putStr $ "At " ++ show point ++ ", got type: "
    let types = concatMap nodeType $ getSourcedNodeInfo $ sourcedNodeInfo $ selectPoint' hf point
    forM_ types $ \typ -> do
      putStrLn (renderHieType df $ recoverFullType typ (hie_types hf))
