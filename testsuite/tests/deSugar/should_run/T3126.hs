{-# LANGUAGE ViewPatterns #-}
{-# LANGUAGE OverloadedStrings #-}
module Main where
import Data.Eq ((==))
import Control.Monad ((>>))
import Data.Bool (Bool(False, True))
import Data.Function (($))
import Data.Eq (Eq)
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)
import Prelude (Num(fromInteger, (+), (*), abs, signum, negate), error)
import Data.String

-- {{{ Num literals
newtype N = N Int deriving (Show,Eq)

instance Num N where
  fromInteger 0 = error "0"
  fromInteger 1 = N 0
  fromInteger _ = N 1
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  negate = error "negate: not implemented"

f x = case x of
        1 -> False
        0 -> True
        _ -> error "f: unexpected value"

g x = case x of
        1 -> False
        _ -> case x of
              0 -> True
              _ -> error "No match"

testNum = do
  print $ g (N 0)
  print $ f (N 0)

-- }}}

-- {{{ IsString literals
newtype S = S String deriving Eq

instance IsString S where 
  fromString []    = error "[]"
  fromString (_:_) = S "."

fs x = case x of
        "." -> False
        ""  -> True
        _ -> error "fs: unexpected value"

gs x = case x of
        "." -> False
        _   -> case x of
                 "" -> True
                 _  -> error "No match"

testIsString = do
  print $ gs (S ".")
  print $ fs (S ".")

-- }}}

main = do { testNum; testIsString }

