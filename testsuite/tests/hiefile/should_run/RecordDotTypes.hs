{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE NoFieldSelectors #-}

module Main where

import Control.Monad ((>>), (>>=))
import GHC.Records (getField)
import Prelude (fromInteger)

import Data.List ((++))
import Data.Maybe (maybe)
import Data.Function (id, ($))
import Data.Eq (Eq)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (putStr, putStrLn)
import Prelude (Integer, error)

import TestUtils
import qualified Data.Map as M
import Data.Foldable

data MyRecord = MyRecord
  { a :: String
  , b :: Integer
  , c :: MyChild
  } deriving (Eq, Show)

newtype MyChild = MyChild
  { z :: String
  } deriving (Eq, Show)

x = MyRecord { a = "Hello", b = 12, c = MyChild { z = "there" } }
y = x.a ++ show x.b ++ x.c.z
--  ^             ^    ^  ^^
--  1             2    3  45

p1,p2,p3,p4 :: (Int,Int)
p1 = (35,6)
p2 = (35,20)
p3 = (35,25)
p4 = (35,28)
p5 = (35,29)

selectPoint' :: HieFile -> (Int,Int) -> HieAST Int
selectPoint' hf loc =
  maybe (error "point not found") id $ selectPoint hf loc

main = do
  (df, hf) <- readTestHie "RecordDotTypes.hie"
  forM_ [p1,p2,p3,p4,p5] $ \point -> do
    putStr $ "At " ++ show point ++ ", got type: "
    let types = concatMap nodeType $ getSourcedNodeInfo $ sourcedNodeInfo $ selectPoint' hf point
    forM_ types $ \typ -> do
      putStrLn (renderHieType df $ recoverFullType typ (hie_types hf))
