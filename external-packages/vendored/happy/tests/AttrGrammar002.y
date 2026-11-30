
%tokentype { Char }

%token minus { '-' }
%token plus  { '+' }
%token one   { '1' }
%token zero  { '0' }

%attributetype { Attrs }
%attribute value { Integer }
%attribute pos   { Int }

%name parse start

%monad { Maybe }

%%

start 
   : num { $$ = $1 }

num 
   : bits        { $$ = $1       ; $1.pos = 0 }
   | plus bits   { $$ = $2       ; $2.pos = 0 }
   | minus bits  { $$ = negate $2; $2.pos = 0 }

bits
   : bit         { $$ = $1
                 ; $1.pos = $$.pos 
                 }

   | bits bit    { $$ = $1 + $2
                 ; $1.pos = $$.pos + 1
                 ; $2.pos = $$.pos
                 }

bit
   : zero        { $$ = 0 }
   | one         { $$ = 2^($$.pos) }


{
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
happyError msg = fail $ "parse error: "++msg

main = case parse ""      of { Nothing ->
       case parse "abc"   of { Nothing ->
       case parse "0"     of { Just 0  ->
       case parse "1"     of { Just 1  ->
       case parse "101"   of { Just 5  ->
       case parse "111"   of { Just 7  ->
       case parse "10001" of { Just 17 ->
       putStrLn "Test worked";
       _ -> quit }; _ -> quit }; _ -> quit };
       _ -> quit }; _ -> quit }; _ -> quit };
       _ -> quit }

quit = putStrLn "Test Failed"
}
