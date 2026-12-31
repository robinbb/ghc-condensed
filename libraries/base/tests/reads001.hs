-- Test the classic "\SOH" ambiguity

module Main(main) where

import Prelude

import qualified Data.List.NonEmpty as NE

main = do { print soh ; print (length (fst (maybe (error "head: empty list") NE.head (NE.nonEmpty soh)))) ;
            print so  ; print (length (fst (maybe (error "head: empty list") NE.head (NE.nonEmpty so)))) }
     where
        so, soh :: [(String,String)]
        soh = reads "\"\\SOH\"" -- Should read \SOH
        so  = reads "\"\\SOx\"" -- Should read \SO followed by x
