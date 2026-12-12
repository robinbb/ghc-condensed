-- Test the classic "\SOH" ambiguity

module Main(main) where

import Control.Monad ((>>))

import Data.List (length)
import Data.Tuple (fst)
import Data.String (String)
import Text.Read (reads)
import System.IO (print)
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

main = do { print soh ; print (length (fst (maybe (error "head: empty list") NE.head (NE.nonEmpty soh)))) ;
            print so  ; print (length (fst (maybe (error "head: empty list") NE.head (NE.nonEmpty so)))) }
     where
        so, soh :: [(String,String)]
        soh = reads "\"\\SOH\"" -- Should read \SOH
        so  = reads "\"\\SOx\"" -- Should read \SO followed by x
