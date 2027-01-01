-- See <https://github.com/haskell/happy/issues/91> for more information
%name parse prod

%tokentype { Tok }

%monad { P } { bindP } { returnP }
%error { error "parse error" }
%lexer { lexer } { EOF }

%token
  IDENT  { Identifier $$ }

%%

prod :: { () }
  : IDENT { () }

{

import Prelude (Bool, Either(Left, Right), IO, Maybe(Just, Nothing), String,
                break, concat, elem, error, fail, fromInteger, fromRational,
                fst, length, map, negate, not, null, otherwise, putStr,
                putStrLn, readFile, return, show, take, takeWhile, unlines,
                writeFile, (++), (&&), ($), (>>), (>>=), (/=), (==), (>),
                (-))
data Tok = EOF | Identifier String

type P a = String -> (a, String)

bindP :: P a -> (a -> P b) -> P b
bindP p f s = let (x,s') = p s in f x s'

returnP :: a -> P a
returnP = (,)

lexer :: (Tok -> P a) -> P a
lexer cont s = cont (case s of { "" -> EOF; _ -> Identifier s }) ""

main = pure ()

}
