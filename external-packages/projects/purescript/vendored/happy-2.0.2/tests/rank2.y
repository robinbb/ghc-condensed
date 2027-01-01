{
module Main where

import Prelude (Bool, Either(Left, Right), Maybe(Just, Nothing), Num((-)),
                String, break, concat, elem, error, fail, fromInteger,
                fromRational, fst, length, map, negate, not, null,
                otherwise, return, show, take, takeWhile, unlines, (++),
                (&&), ($), (>>), (>>=), (/=), (==), (>))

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
