{-
(c) The University of Glasgow 2006
(c) The GRASP/AQUA Project, Glasgow University, 1992-1998

-}


module GHC.Core.TyCon.Set (
        -- * TyCons set type
        TyConSet,

        -- ** Manipulating these sets
        emptyTyConSet,
        elemTyConSet, extendTyConSet,
        nameSetAll
    ) where

import GHC.Prelude

import GHC.Types.Unique.Set
import GHC.Core.TyCon (TyCon)

type TyConSet = UniqSet TyCon

emptyTyConSet       :: TyConSet
extendTyConSet    :: TyConSet -> TyCon -> TyConSet
elemTyConSet        :: TyCon -> TyConSet -> Bool

emptyTyConSet      = emptyUniqSet
extendTyConSet     = addOneToUniqSet
elemTyConSet       = elementOfUniqSet


nameSetAll :: (TyCon -> Bool) -> TyConSet -> Bool
nameSetAll = uniqSetAll
