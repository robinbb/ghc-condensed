-- Testing the %shift directive

{
module Main where

import Prelude (Bool, Either(Left, Right), Maybe(Just, Nothing), String,
                break, concat, elem, error, fail, fromInteger, fromRational,
                fst, length, map, negate, not, null, otherwise, return,
                show, take, takeWhile, unlines, (++), (&&), ($), (>>),
                (>>=), (/=), (==), (>), (-))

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
