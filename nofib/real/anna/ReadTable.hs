
-- ==========================================================--
-- === Read the lattice table.               ReadTable.hs ===--
-- ==========================================================--

module ReadTable where
import Prelude (fromInteger)
import Data.List (dropWhile, takeWhile, (++))
import Data.Bool (Bool(True), otherwise)
import Data.Function (const)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Num((+)))
import BaseDefs
import MyUtils
import Parser2

import Data.Char(isDigit) -- 1.3

-- ==========================================================--
--
rtReadTable :: String -> [(Domain, Int)]

rtReadTable s
   = case rtTable (rtLex 1 s) of
        PFail []
           -> myFail "Unexpected end of lattice table"
        PFail ((n,_):_)
           -> myFail ("Syntax error in lattice table, line " ++ show n ++ ".")
        POk tab []
           -> tab
        POk _ ((n,_):_)
           -> myFail ("Syntax error in lattice table, line " ++ show n ++ ".")


-- ==========================================================--
--
rtLex :: Int -> String -> [Token]

rtLex _ [] = []

rtLex n ('\n':cs) = rtLex (n+1) cs
rtLex n (' ':cs) = rtLex n cs
rtLex n ('\t':cs) = rtLex n cs

rtLex n ('(':cs) = (n, "("):rtLex n cs
rtLex n (')':cs) = (n, ")"):rtLex n cs
rtLex n ('[':cs) = (n, "["):rtLex n cs
rtLex n (']':cs) = (n, "]"):rtLex n cs
rtLex n (',':cs) = (n, ","):rtLex n cs

rtLex n ('T':'w':'o':cs)          = (n, "T"):rtLex n cs
rtLex n ('F':'u':'n':'c':cs)      = (n, "F"):rtLex n cs
rtLex n ('L':'i':'f':'t':'1':cs)  = (n, "L"):rtLex n cs
rtLex n ('L':'i':'f':'t':'2':cs)  = (n, "M"):rtLex n cs

rtLex n (c:cs)
   | isDigit c
   = (n, c:takeWhile isDigit cs):rtLex n (dropWhile isDigit cs)
   | otherwise
   = myFail ("Illegal character " ++ show c ++
           " in lattice table, line " ++ show n ++ "." )


-- ==========================================================--
--
rtPWithComma p = paThen2 (\a _ -> a) p (paLit ",")

-- ==========================================================--
--
rtListMain p
  = paAlts
    [ ( (=="]"),
        paApply (paLit "]") (const []) ),

      ( const True,
        paThen3 (\a b _ -> a ++ [b])
               (paZeroOrMore (rtPWithComma p)) p (paLit "]") ) ]

-- ==========================================================--
--
rtList p = paThen2 (\_ b -> b) (paLit "[") (rtListMain p)

-- ==========================================================--
--
rtListDomain = rtList rtDomain

-- ==========================================================--
--
rtDomain
  = paAlts
    [
       ( (=="("), paThen3 (\_ b _ -> b) (paLit "(") rtDomain (paLit ")") ),
       ( (=="T"), paApply (paLit "T") (const Two) ),
       ( (=="L"), paThen2 (\_ b -> Lift1 b) (paLit "L") rtListDomain ),
       ( (=="M"), paThen2 (\_ b -> Lift2 b) (paLit "M") rtListDomain ),
       ( (=="F"), paThen3 (\_ b c -> Func b c)
                          (paLit "F") rtListDomain rtDomain )
    ]

-- ==========================================================--
--
rtPair pa pb
   = paThen4 (\_ b _ d -> (b,d)) (paLit "(") pa (paLit ",") (
     paThen2 (\a _ -> a)         pb (paLit ")") )

-- ==========================================================--
--
rtTable
  = rtList (rtPair rtDomain paNum)


-- ==========================================================--
-- === end                                   ReadTable.hs ===--
-- ==========================================================--
