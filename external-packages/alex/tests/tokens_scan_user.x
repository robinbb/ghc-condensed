{
module Main (main) where
import Prelude (Bool, Char, Eq((/=), (==)), Int, Maybe(Just, Nothing), Show,
                String, error, fromEnum, fromInteger, fromIntegral, map,
                maybe, otherwise, seq, take, (+), (>=), (<=), (<), (.),
                (&&), (||))
import qualified Data.List.NonEmpty as NE
import System.Exit
}

%wrapper "basic" -- Defines: AlexInput, alexGetByte, alexPrevChar

$digit = 0-9
$alpha = [a-zA-Z]
$ws    = [\ \t\n]

tokens :-

  5 / {\ u _ibt _l _iat -> u == FiveIsMagic} { \s -> TFive ((maybe (error "head: empty list") NE.head . NE.nonEmpty) s) }
  $digit { \s -> TDigit ((maybe (error "head: empty list") NE.head . NE.nonEmpty) s) }
  $alpha { \s -> TAlpha ((maybe (error "head: empty list") NE.head . NE.nonEmpty) s) }
  $ws    { \s -> TWSpace ((maybe (error "head: empty list") NE.head . NE.nonEmpty) s) }

{

data Token = TDigit Char
           | TAlpha Char
           | TWSpace Char
           | TFive Char -- Predicated only
           | TLexError
    deriving (Eq,Show)

data UserLexerMode = NormalMode
                   | FiveIsMagic
    deriving Eq

main | test1 /= result1 = exitFailure
     | test2 /= result2 = exitFailure
     -- all succeeded
     | otherwise        = exitWith ExitSuccess

run_lexer :: UserLexerMode -> String -> [Token]
run_lexer m s = go ('\n', [], s)
    where go i@(_,_,s') = case alexScanUser m i 0 of
                     AlexEOF             -> []
                     AlexError  _i       -> [TLexError]
                     AlexSkip   i' _len  ->                   go i'
                     AlexToken  i' len t -> t (take len s') : go i'

test1 = run_lexer FiveIsMagic "5 x"
result1 = [TFive '5',TWSpace ' ',TAlpha 'x']

test2 = run_lexer NormalMode "5 x"
result2 = [TDigit '5',TWSpace ' ',TAlpha 'x']
}
