{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude

import TestUtils
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.Maybe
import GHC.Plugins (nameOccName, occNameString, isDerivedOccName)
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
points = [(15,1), (17,9), (19,1), (21,6), (23,6), (25,7), (27,2), (29,9), (31,13), (32,13), (34,6), (36,30)]

getIdentifierEntityInfo :: HieFile -> Identifier -> S.Set EntityInfo
getIdentifierEntityInfo hf (Right ident) = M.findWithDefault S.empty ident (hie_entity_infos hf)
getIdentifierEntityInfo _ (Left _) = S.empty

isNotDerived :: (Identifier, a) -> Bool
isNotDerived ((Right name), _) = not $ isDerivedOccName (nameOccName name)
isNotDerived ((Left _), _) = True
main = do
  (_, hf) <- readTestHie "T24544.hie"
  let asts = fmap (fromMaybe (error "nothing") . selectPoint hf) points
      idents = concatMap (M.toList . sourcedNodeIdents . sourcedNodeInfo) asts
      names = map (\(x, _) -> (either hsModuleNameString (occNameString . nameOccName) x, getIdentifierEntityInfo hf x)) $ filter isNotDerived idents
  mapM_ (print) names
