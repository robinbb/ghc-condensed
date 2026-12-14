{-# OPTIONS_HAPPY --ghc --array --coerce --strict #-}

{
import Control.Monad (fail)
import Prelude (fromInteger, fromRational, negate)
import Data.List (break, concat, elem, length, map, null, take,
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
import System.IO (IO, putStr, putStrLn, readFile, writeFile)
import Prelude (Num((-)), error)
import Data.Char
}

%tokentype { Token }

%token
        '*'     { Sym '*' }
        '+'     { Sym '+' }
        '-'     { Sym '-' }
        '('     { Sym '(' }
        ')'     { Sym ')' }
        i       { AnInt $$ }

%%

E :: {Tree}
 : E '+' E      { Plus  $1 $3 }
 | E '*' E      { Times $1 $3 }
 | E '-' E      { Minus $1 $3 }
 | '(' E ')'    { Pars  $2 }
 | i            { Const $1 }



{

data Token
        = TokenEOF
        | Sym Char
        | AnInt {getInt :: Int}
  deriving (Show,Eq, Ord)

data Tree
        = Plus Tree Tree
        | Times Tree Tree
        | Minus Tree Tree
        | Pars Tree
        | Const Int
  deriving Show

lexer :: String -> [Token]
lexer [] = []
lexer (' ':cs) = lexer cs

lexer (c:cs) | c `elem` "+*-()"
 = Sym c : lexer cs

lexer (c:cs) | isDigit c
 = let (yes,no) = span isDigit cs in AnInt (read $ c:yes) : lexer no

happyError _ = error "Parse error"

main :: IO ()
main = print $ happyParse $ lexer "1+3"
}
