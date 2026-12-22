{
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

}

%name calc
%tokentype { Token }
%token.complete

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

happyError _ = ioError (userError "parse error")
}
