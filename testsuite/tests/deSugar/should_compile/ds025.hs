-- !!! ds025 -- overloaded assoc -- AbsBinds

module ShouldCompile where

import Data.List (null, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))
import Text.Show (Show(show))
import Prelude (error, maybe)
import qualified Data.List.NonEmpty as NE

ehead xs loc | null xs = error ("4"++loc)
             | True = maybe (error "head: empty list") NE.head (NE.nonEmpty xs)

assoc key lst loc
   = if (null res) then error ("1"++loc++"2"++(show key))
                   else (ehead res "3")
     where res = [ val | (key',val) <- lst, key==key']

assocMaybe :: (Eq a) => a -> [(a,b)] -> Maybe b
assocMaybe key lst
 = if (null res) then Nothing else (Just (maybe (error "head: empty list") NE.head (NE.nonEmpty res)))
   where res =  [ val | (key',val) <- lst, key==key']
