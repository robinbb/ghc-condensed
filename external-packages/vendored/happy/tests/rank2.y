{
{-# LANGUAGE GADTs #-}
module Main where

import Control.Monad (fail)
import Prelude (fromInteger, fromRational, negate)

import Data.List (break, concat, elem, last, length, map, null, take,
                  takeWhile, unlines, words, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Tuple (fst)
import Data.Bool (Bool, not, otherwise, (&&))
import Data.Function (($))
import Control.Monad (Monad(return, (>>), (>>=)))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((>)))
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Num((-)), error)

import System.IO
import Data.Char
}

%name calc
%tokentype { Token }

%token tok { Token }

%monad { IO } { (>>=) } { return }

%%

ib :: { (Int, Double, Bool) }
   : f n { ($1 $2, $1 $2, $1 True) }

f :: { forall a. a -> a }
  : { id }

n :: { forall a. Num a => a }
  : { 5 }

{
main = calc [] >>= print

data Token = Token

lexer :: String -> [Token]
lexer _ = []

happyError tokens = ioError (userError "parse error")
}
