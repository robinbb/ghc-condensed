{-
 -  Fulsom (The Solid Modeller, written in Haskell)
 -
 -  Copyright 1990,1991,1992,1993 Duncan Sinclair
 -
 - Permissiom to use, copy, modify, and distribute this software for any
 - purpose and without fee is hereby granted, provided that the above
 - copyright notice and this permission notice appear in all copies, and
 - that my name not be used in advertising or publicity pertaining to this
 - software without specific, written prior permission.  I makes no
 - representations about the suitability of this software for any purpose.
 - It is provided ``as is'' without express or implied warranty.
 -
 - Duncan Sinclair 1993.
 -
 - Oct-tree to Quad-tree processing.
 -
 -}

module Quad(quadoct) where

import Types
import Prelude (error)

quadoct o = qo o Q_Empty

qo (_        ) q@(Q_Full _) = q
qo (O_Empty  ) (q         ) = q
qo (O_Sub s l) (Q_Empty   ) = Q_Sub s z
                   where
                     (l0, ll1) = case l of { l0':ll1' -> (l0', ll1'); _ -> error "qo: unexpected value" }   ; (l1, ll2) = case ll1 of { l1':ll2' -> (l1', ll2'); _ -> error "qo: unexpected value" }
                     (l2, ll3) = case ll2 of { l2':ll3' -> (l2', ll3'); _ -> error "qo: unexpected value" } ; (l3, ll4) = case ll3 of { l3':ll4' -> (l3', ll4'); _ -> error "qo: unexpected value" }
                     (l4, ll5) = case ll4 of { l4':ll5' -> (l4', ll5'); _ -> error "qo: unexpected value" } ; (l5, ll6) = case ll5 of { l5':ll6' -> (l5', ll6'); _ -> error "qo: unexpected value" }
                     (l6, ll7) = case ll6 of { l6':ll7' -> (l6', ll7'); _ -> error "qo: unexpected value" } ; l7 = case ll7 of { l7':_ -> l7'; _ -> error "qo: unexpected value" }
                     z = [ qo (l1) (qo (l0) Q_Empty) ,
                           qo (l3) (qo (l2) Q_Empty) ,
                           qo (l5) (qo (l4) Q_Empty) ,
                           qo (l7) (qo (l6) Q_Empty) ]
qo (O_Sub _ l) (Q_Sub t k) = Q_Sub t z
                   where
                     (l0, ll1) = case l of { l0':ll1' -> (l0', ll1'); _ -> error "qo: unexpected value" }   ; (l1, ll2) = case ll1 of { l1':ll2' -> (l1', ll2'); _ -> error "qo: unexpected value" }
                     (l2, ll3) = case ll2 of { l2':ll3' -> (l2', ll3'); _ -> error "qo: unexpected value" } ; (l3, ll4) = case ll3 of { l3':ll4' -> (l3', ll4'); _ -> error "qo: unexpected value" }
                     (l4, ll5) = case ll4 of { l4':ll5' -> (l4', ll5'); _ -> error "qo: unexpected value" } ; (l5, ll6) = case ll5 of { l5':ll6' -> (l5', ll6'); _ -> error "qo: unexpected value" }
                     (l6, ll7) = case ll6 of { l6':ll7' -> (l6', ll7'); _ -> error "qo: unexpected value" } ; l7 = case ll7 of { l7':_ -> l7'; _ -> error "qo: unexpected value" }
                     (k0, kk1) = case k of { k0':kk1' -> (k0', kk1'); _ -> error "qo: unexpected value" }   ; (k1, kk2) = case kk1 of { k1':kk2' -> (k1', kk2'); _ -> error "qo: unexpected value" }
                     (k2, kk3) = case kk2 of { k2':kk3' -> (k2', kk3'); _ -> error "qo: unexpected value" } ; k3 = case kk3 of { k3':_ -> k3'; _ -> error "qo: unexpected value" }
                     z = [ qo (l1) (qo (l0) (k0)) ,
                           qo (l3) (qo (l2) (k1)) ,
                           qo (l5) (qo (l4) (k2)) ,
                           qo (l7) (qo (l6) (k3)) ]
qo o@(O_Full _) (Q_Sub t k) = Q_Sub t z
                   where
                     (k0, kk1) = case k of { k0':kk1' -> (k0', kk1'); _ -> error "qo: unexpected value" }   ; (k1, kk2) = case kk1 of { k1':kk2' -> (k1', kk2'); _ -> error "qo: unexpected value" }
                     (k2, kk3) = case kk2 of { k2':kk3' -> (k2', kk3'); _ -> error "qo: unexpected value" } ; k3 = case kk3 of { k3':_ -> k3'; _ -> error "qo: unexpected value" }
                     z = [ qo o (k0) , qo o (k1) ,
                           qo o (k2) , qo o (k3) ]
qo (O_Full s ) (_         ) = Q_Full s
qo _ _ = error "qo: unexpected arguments"

