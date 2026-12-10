{-      The purpose of this is to test that record update is
        sufficiently polymorphic.  See comments with
        tcExpr (RecordUpd) in GHC.Tc.Gen.Expr
-}

module Main where

import Prelude (error, fromInteger)

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.Int (Int)
import System.IO (print)

data T a b c d  = MkT1 { op1 :: a, op2 :: b }
               | MkT2 { op1 :: a, op3 :: c }
               | MkT3 { op4 :: a, op5 :: d }

update1 :: a2 -> T a b c d -> T a2 b c d2
update1 x t = case t of
  MkT3 {} -> error "update1: MkT3 has no op1"
  _       -> t { op1 = x }
        -- NB: the MkT3.op4 case doesn't constrain the result because
        -- it doesn't have an op1 field; the match before each update
        -- makes it total (a record update that may fail is an error in
        -- this compiler)

update2 :: a2 -> T a b c d -> T a2 b2 c2 d
update2 x t = case t of
  MkT3 {} -> t { op4 = x }
  _       -> error "update2: only MkT3 has op4"

main = print (case update2 True $
                   MkT3 { op4 = case update1 (1::Int) $
                                     MkT1 { op1 = True, op2 = error "op2" } of
                                  MkT1 { op2 = v } -> v
                                  _ -> error "No match in record selector op2",
                          op5 = error "op5"
                   } of
                MkT3 { op4 = v } -> v
                _ -> error "No match in record selector op4")
