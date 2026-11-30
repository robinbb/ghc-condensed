{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TypeFamilies #-}
module Main where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.List (concatMap, filter, map)
import Data.Bool (Bool(True), not)
import Data.Function (($), (.))
import Data.Functor (Functor(fmap))
import Control.Monad (mapM_)
import Data.Int (Int)
import System.IO (print)
import Prelude (error)

import TestUtils
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.Either
import Data.Maybe
import GHC.Plugins (nameStableString, nameOccName, occNameString, isDerivedOccName)
import GHC.Iface.Ext.Types
import Language.Haskell.Syntax.Module.Name (hsModuleNameString)
-- data EntityInfo
--   =
--   EntityVariable
boo = 1
--   | EntityFunction
foo :: a -> a
--   | EntityTypeVariable
foo a = a
--   | EntityTypeConstructor
data DataFoo
--   | EntityDataConstructor
   = DFoo
--   | EntityTypeClass
class ClassBoo a where
--   | EntityClassMethod
  cboo :: a
--   | EntityPatternSynonym
pattern PatternFoo = 1
--   | EntityTypeFamily
type family FamilyFoo
data family DataFamilyBar
--   | EntityTypeSynonym
type TypeSynonymFoo = Int
--   | EntityRecordField
data RecordFoo = RecordFoo { recordFoo :: Int }

points :: [(Int,Int)]
points = [(29,1), (31,9), (33,1), (35,6), (37,6), (39,7), (41,2), (43,9), (45,13), (46,13), (48,6), (50,30)]

getIdentifierEntityInfo :: HieFile -> Identifier -> S.Set EntityInfo
getIdentifierEntityInfo hf (Right ident) = M.findWithDefault S.empty ident (hie_entity_infos hf)
getIdentifierEntityInfo hf (Left _) = S.empty

isNotDerived :: (Identifier, a) -> Bool
isNotDerived ((Right name), _) = not $ isDerivedOccName (nameOccName name)
isNotDerived ((Left _), _) = True
main = do
  (df, hf) <- readTestHie "T24544.hie"
  let asts = fmap (fromMaybe (error "nothing") . selectPoint hf) points
      idents = concatMap (M.toList . sourcedNodeIdents . sourcedNodeInfo) asts
      names = map (\(x, _) -> (either hsModuleNameString (occNameString . nameOccName) x, getIdentifierEntityInfo hf x)) $ filter isNotDerived idents
  mapM_ (print) names
