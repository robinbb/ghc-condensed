-- This module demonstrates a bug in the original 1.11 release of Happy.

{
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
import Control.Exception as Exception
}

%name parse

%tokentype { Tok }
%token
      '+'  { Plus }
      '/'  { Divide }
      int  { Num $$ }

%left '+'
%left '*'
%nonassoc '/'

%%
E    : E '+' E  { Plus' $1 $3 }
     | E '/' E  { Divide' $1 $3 }
     | int      { Num' $1 }

{
happyError :: [Tok] -> a
happyError s = error (concatMap show s)

data Tok = Plus | Divide | Num Int deriving Show

data Syn = Plus' Syn Syn | Divide' Syn Syn | Num' Int deriving Show

-- due to a bug in conflict resolution, this caused a parse error:
tokens1 = [Num 6, Divide, Num 7, Plus, Num 8]

main = print (parse tokens1)
}
