-- Testing the %shift directive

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
import Data.Char
}

%expect 0    -- We must resolve the conflicts with %shift
%name group_a
%tokentype { Token }

%token 'A' { A }

%%
exp : exp 'A'       %shift { $1 ++ ",A" }
    | exp 'A' 'A'          { $1 ++ ",2A" }
    |                      { "S" }

{
main =
  if group_a [A, A, A] == "S,2A,A"
    then return ()
    else error "bad parse"

data Token = A

happyError _ = error "parse error"
}
