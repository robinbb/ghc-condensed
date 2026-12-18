 module Parse(Parse(..),whiteSpace,seperatedBy) where
 import Prelude (fromInteger, maybe)
 import Prelude (($))
 import Data.List (all, dropWhile, map, (++))
 import Data.Bool (Bool(True))
 import Data.Function ((.))
 import Data.Eq (Eq((/=)))
 import Data.Ord (Ord((>=)))
 import Data.Int (Int)
 import Data.String (String)
 import Data.Char -- 1.3
 import StdLib
 import Prelude (error)
 import qualified Data.List.NonEmpty as NE
 class Parse a where
        parseFile :: String -> [a]
        parseLine :: String -> a
        parse :: String -> (a,String)
        parseType :: String -> (a,String)
        forced :: a -> Bool

        parseFile string | all forced x = x
                        -- The where-bound list is annotated because this compiler
                        -- has no monomorphism restriction: unannotated it generalises
                        -- and `forced` becomes ambiguous.
                        where x = map parseLine (lines' string) :: [a]
        parseFile _ = error "parseFile: unexpected argument"
        parseLine = pl . parse where pl (a,_) = a
        parse = parseType . whiteSpace
        forced _ = True

 instance Parse Int where
        parseType str = pl (span' isDigit str)
                where   pl (l,r) = (strToInt l,r)
        forced n | n>=0 = True
        forced _ = error "forced: unexpected argument"
 instance Parse Char where
        parseType (ch:str) = (ch,str)
        parseType _ = error "parseType: unexpected argument"
        forced _ = True
 instance (Parse a) => Parse [a] where
         parseType more = (map parseLine (seperatedBy ',' (l++",")),out)
                        where   (l, out) = (\case { (l',']':out') -> (l', out'); _ -> error "parseType: unexpected value" }) $ span' (\x->x/=']') (maybe (error "tail: empty list") NE.tail (NE.nonEmpty more))
         forced = all forced
 seperatedBy :: Char -> String -> [String]
 seperatedBy _ [] = []
 seperatedBy ch xs = twaddle ch (span' (\x->x/=ch) xs)
                where   twaddle ch' (l,_:r) = l:seperatedBy ch' r
                        twaddle _ _ = error "twaddle: unexpected arguments"
 whiteSpace :: String -> String
 whiteSpace = dropWhile isSpace
