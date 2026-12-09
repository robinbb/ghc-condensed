{-# LANGUAGE OverloadedRecordDot #-}

module T24891a where

import Data.Int (Int)

import GHC.Records

data Dot = No | Yes {sel2 :: Int}

accessDot :: HasField "sel2" t Int => t -> Int
accessDot x = x.sel2 -- accepted: the constraint is given

solveDot :: Dot -> Int
solveDot = accessDot -- error: the constraint is solved for a partial field
