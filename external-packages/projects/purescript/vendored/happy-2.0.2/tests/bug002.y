{
module Main where
import Prelude (Bool, Either(Left, Right), IO, Maybe(Just, Nothing), String,
                break, concat, elem, error, fail, fromInteger, fromRational,
                fst, length, map, negate, not, null, otherwise, putStr,
                putStrLn, readFile, return, show, take, takeWhile, unlines,
                writeFile, (++), (&&), ($), (>>), (>>=), (/=), (==), (>),
                (-))
}

%name parser
%token foo { 1 }
%tokentype { Int }

%%

-- two productions for the same non-terminal should work
Foo : {- empty -} { () }
Foo : Foo foo     { () } 

{ 
main = return ()
happyError = undefined
}
