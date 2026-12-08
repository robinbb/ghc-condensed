{-# Language CPP, TypeFamilies, TemplateHaskell, GADTs, TypeOperators, ConstraintKinds #-}

#if __GLASGOW_HASKELL__ < 806
#endif

#if __GLASGOW_HASKELL__ >= 810
{-# Language TypeApplications #-}
{-# Language UnliftedNewtypes #-}
#endif

#if MIN_VERSION_template_haskell(2,20,0)
{-# Language TypeData #-}
#endif

-- We should aim to enable -Wincomplete-uni-patterns long-term. See #121.

{-|
Module      : Types
Description : Test cases for the th-abstraction package
Copyright   : Eric Mertens 2017
License     : ISC
Maintainer  : emertens@gmail.com

This module defined types used for testing features of @th-abstraction@
on various versions of GHC.

-}
module Types where

import Prelude (fromInteger)
import Prelude (error, ($))

import Data.List (map)
import Data.Maybe (Maybe(Just))
import Data.Either (Either)
import Data.Bool (Bool)
import Data.Char (Char)
import Data.Function ((.))
import Data.Int (Int)
import Text.Read (Read)
import Text.Show (Show)
import Prelude (Double, type (~))

import Data.Kind

import Language.Haskell.TH hiding (Type)
import Language.Haskell.TH.Datatype

#if __GLASGOW_HASKELL__ >= 810
import GHC.Exts (Any, TYPE)
#endif

type Gadt1Int = Gadt1 Int

infixr 6 :**:
data Gadt1 (a :: Type) where
  Gadtc1 :: Int          -> Gadt1Int
  Gadtc2 :: (a,a)        -> Gadt1 a
  (:**:) :: Bool -> Char -> Gadt1 ()     -- This is declared infix
  (:!!:) :: Char -> Bool -> Gadt1 Double -- This is not

data Adt1 (a :: Type) (b :: Type) = Adtc1 (a,b) | Bool `Adtc2` Int

data Gadtrec1 a where
  Gadtrecc1, Gadtrecc2 :: { gadtrec1a :: a, gadtrec1b :: b } -> Gadtrec1 (a,b)

data Equal :: Type -> Type -> Type -> Type where
  Equalc :: (Read a, Show a) => [a] -> Maybe a -> Equal a a a

data Showable :: Type where
  Showable :: Show a => a -> Showable

data R = R1 { field1, field2 :: Int }

data Gadt2 :: Type -> Type -> Type where
  Gadt2c1 :: Gadt2 a [a]
  Gadt2c2 :: Gadt2 [a] a
  Gadt2c3 :: Gadt2 [a] [a]

data VoidStoS (f :: Type -> Type)

data StrictDemo = StrictDemo Int !Int {-# UNPACK #-} !Int

type (:+:) = Either

data MyPair a b = a :^: b

-- Data families
data family T43Fam

type Id (a :: Type) = a

data family DF (a :: Type)
data instance DF (Maybe a) = DFMaybe Int [a]

data family DF1 (a :: k)
data instance DF1 (b :: Type) = DF1 b

data family Quoted (a :: Type)

data family Poly (a :: k)
data instance Poly a = MkPoly

data family GadtFam (a :: Type) (b :: Type)
data instance GadtFam c d where
  MkGadtFam1 :: x   -> y                     -> GadtFam y x
  (:&&:)     :: e   -> f                     -> GadtFam [e] f     -- This is declard infix
  (:^^:)     :: Int -> Int                   -> GadtFam Int Int   -- This is not
  (:#%:)     :: { famRec1, famRec2 :: Bool } -> GadtFam Bool Bool -- Nor is this
  MkGadtFam4 :: (Int ~ z) => z               -> GadtFam z z
  MkGadtFam5 :: (q ~ Char) => q              -> GadtFam Bool Bool
infixl 3 :&&:, :#%:

data family FamLocalDec1 a
data family FamLocalDec2 a b c

data family   T46 a b c
data instance T46 (f (p :: Type)) (f p) q = MkT46 q

data family   T73 a   b
data instance T73 Int b = MkT73 b

data family T95 :: Type -> Type
data instance T95 [a] = MkT95 a

type Konst (a :: Constraint) (b :: Constraint) = a
type PredSyn1 a b = Konst (Show a) (Read b)
type PredSyn2 a b = Konst (PredSyn1 a b) (Show a)
type PredSyn3 c   = Int ~ c

data PredSynT =
    PredSyn1 Int Int => MkPredSynT1 Int
  | PredSyn2 Int Int => MkPredSynT2 Int
  | PredSyn3 Int     => MkPredSynT3 Int

data T37a (k :: Type) :: k -> Type where
  MkT37a :: T37a Bool a

#if __GLASGOW_HASKELL__ >= 810
type T37b :: k -> Type
#endif
data T37b (a :: k) where
  MkT37b :: forall (a :: Bool). T37b a

#if __GLASGOW_HASKELL__ >= 810
type T37c :: k -> Type
#endif
data T37c (a :: k) where
  MkT37c :: T37c Bool

data Prox (a :: k) = Prox

data T48 :: Type -> Type where
  MkT48 :: forall a (x :: a). Prox x -> T48 a

data T75 (k :: Type) where
  MkT75 :: forall k (a :: k). Prox a -> T75 k

#if MIN_VERSION_template_haskell(2,20,0)
type data T100 = MkT100
#endif

#if __GLASGOW_HASKELL__ >= 810
type T107 :: TYPE r
newtype T107 where
  MkT107 :: forall r. Any @(TYPE r) -> T107 @r
#endif

-- We must define these here due to Template Haskell staging restrictions
justCI :: ConstructorInfo
justCI =
  ConstructorInfo
    { constructorName       = 'Just
    , constructorVars       = []
    , constructorContext    = []
    , constructorFields     = [VarT (mkName "a")]
    , constructorStrictness = [notStrictAnnot]
    , constructorVariant    = NormalConstructor
    }

gadtRecVanillaCI :: ConstructorInfo
gadtRecVanillaCI =
  ConstructorInfo
    { constructorName       = 'Gadtrecc1
    , constructorVars       = [v1K, v2K]
    , constructorContext    =
         [equalPred a (AppT (AppT (TupleT 2) (VarT v1)) (VarT v2))]
    , constructorFields     = [VarT v1, VarT v2]
    , constructorStrictness = [notStrictAnnot, notStrictAnnot]
    , constructorVariant    = RecordConstructor ['gadtrec1a, 'gadtrec1b] }
  where
    a             = VarT (mkName "a")
    (names, v1, v2) = case map mkName ["v1","v2"] of { names@[v1,v2] -> (names, v1, v2); _ -> error "names: unexpected value" }
    (v1K, v2K) = (\case { [v1K,v2K] -> (v1K, v2K); _ -> error "gadtRecVanillaCI: unexpected value" }) $ map (\n -> kindedTV n starK) names

gadtRecFamCI :: ConstructorInfo
gadtRecFamCI =
  ConstructorInfo
    { constructorName       = '(:#%:)
    , constructorVars       = []
    , constructorContext    = [ equalPred cTy (ConT ''Bool)
                              , equalPred dTy (ConT ''Bool)
                              ]
    , constructorFields     = [ConT ''Bool, ConT ''Bool]
    , constructorStrictness = [notStrictAnnot, notStrictAnnot]
    , constructorVariant    = RecordConstructor ['famRec1, 'famRec2] }
  where
    (cTy, dTy) = case map (VarT . mkName) ["c", "d"] of { [cTy,dTy] -> (cTy, dTy); _ -> error "gadtRecFamCI: unexpected value" }
