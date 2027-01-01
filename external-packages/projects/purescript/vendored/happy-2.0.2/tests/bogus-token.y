{
module Main where
import Prelude (Bool, Either(Left, Right), IO, Maybe(Just, Nothing), String,
                break, concat, elem, error, fail, fromInteger, fromRational,
                fst, length, map, negate, not, null, otherwise, putStr,
                putStrLn, readFile, return, show, take, takeWhile, unlines,
                writeFile, (++), (&&), ($), (>>), (>>=), (/=), (==), (>),
                (-))
import Control.Exception as Exception
}

%tokentype { Token }
%token A { A }

%name parse

%%

parse : A { () }

{
data Token = A | B

test1 = parse [B]
main =  do Exception.try (print test1 >> fail "Test failed.") :: IO (Either ErrorCall ())
           putStrLn "Test worked"

happyError = error "parse error"
}
