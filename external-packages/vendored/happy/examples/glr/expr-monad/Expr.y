{
-- only list imports here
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
import System.IO (IO, putStr, putStrLn, readFile, writeFile)
import Prelude (Num((-)), error)
import Data.Char
}

%tokentype { Token }

%monad { IO } { (>>=) } { return }
%lexer { lexer } { TokenEOF }

%token
	'*' 	{ Sym '*' }
	'+' 	{ Sym '+' }
	'-' 	{ Sym '-' }
	'(' 	{ Sym '(' }
	')' 	{ Sym ')' }
	i 	{ AnInt $$ }

%%

E :: {Int}
 : E '+' E	{% {-print ($1,$3) >>-} if odd $3 then fail "odd num" else return ($1 + $3) }
 | E '*' E	{ $1 * $3 }
 | E '-' E     	{ $1 - $3 }
 | '(' E ')'    { $2 } 
 | i            { $1 }




{

data Token
	= TokenEOF
	| Sym Char
	| AnInt Int
  deriving (Show,Eq, Ord)


lexer :: String -> [Token]
lexer [] = []
lexer (' ':cs) = lexer cs

lexer (c:cs) | c `elem` "+*-()" 
 = Sym c : lexer cs

lexer (c:cs) | isDigit c 
 = let (yes,no) = span isDigit cs in AnInt (read $ c:yes) : lexer no

}
