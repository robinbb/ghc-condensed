{-# LANGUAGE OverloadedRecordDot #-}

module Main where

import Prelude
import GHC.Records (getField)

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
p1 = (14,20)
p2 = (20,7)
p3 = (26,7)
p4 = (26,8)
p5 = (26,9)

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
