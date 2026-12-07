# Tests for pattern match checker (overlap and exhaustiveness)

# Just do the normal way...
setTestOpts(only_ways(['normal']))

# Bug reports / feature requests
test('T2006', [], compile, [''])
test('T2204', [], compile_fail, [''])
test('T3078', [], compile, [''])
test('T322', [], compile, [''])
test('T366', [], compile, [''])
test('T3927a', [], compile, [''])
test('T3927b', [], compile, [''])
test('T3927', [], compile, [''])
test('T4139', [], compile, [''])
test('T6124', [], compile, [''])
test('T7669a', [], compile, [''])
test('T8970', [], compile, [''])
test('T9951b', [], compile_fail, [''])
test('T9951', [], compile, [''])
test('T10183', [], compile, [''])
test('T11303', normal, compile, ['+RTS -M1G -RTS'])
test('T11276', collect_compiler_stats('bytes allocated',10), compile, ['+RTS -M1G -RTS'])
test('T11303b', collect_compiler_stats('bytes allocated',10), compile, ['+RTS -M1G -RTS'])
test('T11374', collect_compiler_stats('bytes allocated',10), compile, ['+RTS -M1G -RTS'])
test('T11822', collect_compiler_stats('bytes allocated',10), compile_fail, [''])
test('T11195', collect_compiler_stats('bytes allocated',10), compile, ['-package ghc +RTS -M2G -RTS'])
test('T11503', [], compile, [''])
test('T11984', normal, compile, [''])
test('T14086', normal, compile, [''])
test('T14098', normal, compile, [''])
test('T14141', [], compile_fail, [''])
test('T14813', normal, compile, [''])
test('T14899', normal, compile, [''])
test('T15305', normal, compile_fail, [''])
test('T15385', normal, compile, [''])
test('T15450', normal, compile_fail, [''])
test('T15584', normal, compile, [''])
test('T15713', normal, compile, [''])
test('T15753a', normal, compile, [''])
test('T15753b', normal, compile, [''])
test('T15753c', normal, compile_fail, [''])
test('T15753d', normal, compile_fail, [''])
test('T15884', normal, compile, [''])
test('T16289', normal, compile, [''])
test('T17096', collect_compiler_stats('bytes allocated',10), compile, ['+RTS -M2G -RTS'])
test('T17112', normal, compile, [''])
test('T17207', normal, compile, [''])
test('T17207b', normal, compile, [''])
test('T17208', expect_broken(17208), compile, [''])
test('T17215', expect_broken(17215), compile_fail, [''])
test('T17216', expect_broken(17216), compile, [''])
test('T17218', normal, compile_fail, [''])
test('T17219', expect_broken(17219), compile_fail, [''])
test('T17234', normal, compile_fail, [''])
test('T17248', normal, compile_fail, [''])
test('T17340', normal, compile_fail, ['-Wredundant-bang-patterns'])
test('T17357', expect_broken(17357), compile, [''])
test('T17376', normal, compile, [''])
test('T17378', normal, compile, [''])
test('T17465', normal, compile_fail, [''])
test('T17646', normal, compile_fail, [''])
test('T17703', normal, compile, [''])
test('T17725', normal, compile_fail, [''])
test('T17729', normal, compile_fail, [''])
test('T17783', normal, compile, ['-Wincomplete-record-updates'])
test('T17836', collect_compiler_stats('bytes allocated',10), compile, [''])
test('T17836b', collect_compiler_stats('bytes allocated',10), compile_fail, [''])
test('T17977', collect_compiler_stats('bytes allocated',10), compile_fail, [''])
test('T17977b', collect_compiler_stats('bytes allocated',10), compile_fail, [''])
test('T18049', normal, compile, [''])
test('T18249', normal, compile_fail, ['-Wredundant-bang-patterns'])
test('T18273', normal, compile, [''])
test('T18341', normal, compile_fail, [''])
test('T18371', normal, compile, [''])
test('T18371b', normal, compile, [''])
test('T18478', collect_compiler_stats('bytes allocated',10), compile, [''])
test('T18533', normal, compile, [''])
test('T18626', normal, compile, [''])
test('T18572', normal, compile_fail, [''])
test('T18609', normal, compile_fail, [''])
test('T18610', normal, compile_fail, [''])
test('T18670', normal, compile_fail, [''])
test('T18708', normal, compile_fail, [''])
test('T18932', normal, compile_fail, [''])
# Overloaded patterns and rational pattern matching being broken.
test('T19384', expect_broken(19384), compile, [''])
test('T19622', normal, compile, [''])
test('T20631', normal, compile, [''])
test('T20642', normal, compile_fail, [''])
test('T21360', normal, compile, ['-Wincomplete-record-updates'])
test('T21360b', normal, compile, ['-Wincomplete-record-updates'])
test('T23520', normal, compile, ['-Wincomplete-record-updates'])
test('T25164', [extra_files(['T25164_aux.hs']), req_th], multimod_compile, ['T25164', '-v0'])
test(
    'T27314',
    [ omit_ways(llvm_ways), # -finfo-table-map does not work with -fllvm (#26435)
      when(js_arch(), skip) # javascript doesn't support -finfo-table-map yet and yields a warning we don't want to handle here
    ],
    compile,
    ['-Wincomplete-uni-patterns -finfo-table-map']
)

# Other tests
test('pmc001', [], compile_fail, [''])
test('pmc002', [], compile, [''])
test('pmc003', [], compile_fail, [''])
test('pmc004', [], compile_fail, [''])
test('pmc005', [], compile_fail, [''])
test('pmc006', [], compile, [''])
test('pmc007', [], compile_fail, [''])
test('pmc008', [], compile, [''])
test('pmc009', [], compile_fail, ['-package ghc'])
test('pmcOrPats', collect_compiler_stats('bytes allocated',10), compile_fail, [''])
test('T11245', [], compile_fail, [''])
test('T11336b', [], compile_fail, [''])
test('T12949', [],  compile, [''])
test('T12957', [], compile_fail, ['-Wincomplete-record-updates'])
test('T12957a', [], compile, ['-fdefer-type-errors -Wincomplete-record-updates'])
test('PmExprVars', [],  compile, [''])
test('CyclicSubst', [],  compile, [''])
test('CaseOfKnownCon', [], compile_fail, [''])
test('TooManyDeltas', [], compile_fail, ['-fmax-pmcheck-models=0'])
test('LongDistanceInfo', [], compile_fail, [''])
test('LongDistanceDo', [], compile, [''])
test('LongDistanceGRHS', [], compile, [''])
test('T21662', [],  compile, [''])
test('T19271', [],  compile_fail, [''])
test('T21761', [],  compile_fail, [''])
test('T22964', [], compile, [''])
test('T23445', [], compile, [''])
test('T24234', [], compile_fail, ['-Wincomplete-uni-patterns'])
test('T26400', [], compile_fail, [''])
test('T26400b', [], compile, [''])

# Series (inspired) by Luke Maranget

test('PmSeriesS',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('$PYTHON ./genS.py 10'),
       extra_files(['genS.py']),
     ],
     multimod_compile_fail,
     ['S', '-v0'])
test('PmSeriesT',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('$PYTHON ./genT.py 10'),
       extra_files(['genT.py']),
     ],
     multimod_compile,
     ['T', '-v0'])
test('PmSeriesV',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('$PYTHON ./genV.py 6'),
       extra_files(['genV.py']),
     ],
     multimod_compile_fail,
     ['V', '-v0'])
test('PmSeriesG',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('./genG 20'),
       extra_files(['genG']),
     ],
     multimod_compile_fail,
     ['G', '-v0'])

# EmptyCase
test('T10746', [], compile_fail, [''])
test('EmptyCase001', [], compile_fail, [''])
test('EmptyCase002', [], compile_fail, [''])
test('EmptyCase003', [], compile_fail, [''])
test('EmptyCase004', [], compile_fail, [''])
test('EmptyCase005', [], compile_fail, [''])
test('EmptyCase006', [],  compile_fail, [''])
test('EmptyCase007', [],  compile_fail, [''])
test('EmptyCase008', [],  compile_fail, [''])
test('EmptyCase009', [],  compile_fail, [''])
test('EmptyCase010', [],  compile_fail, [''])
test('DsIncompleteRecSel1', normal, compile, ['-Wincomplete-record-selectors'])
test('DsIncompleteRecSel2', normal, compile, ['-Wincomplete-record-selectors'])
test('DsIncompleteRecSel3', [collect_compiler_stats('bytes allocated', 10)], compile, ['-Wincomplete-record-selectors'])
test('T25749', normal, compile, ['-Wincomplete-record-selectors'])
test('DoubleMatch', normal, compile, [''])
test('T24817', normal, compile, [''])
test('T24824', normal, compile, ['-package ghc -Wincomplete-record-selectors'])
test('T24891', normal, compile, ['-Wincomplete-record-selectors'])
test('T25257', normal, compile, [''])
test('T24845', [], compile, [''])
test('T22652', [], compile, [''])
test('T22652a', [], compile, [''])
test('T24867', [], compile_fail, [''])
test('T27360', normal, compile, ['-g3'])
