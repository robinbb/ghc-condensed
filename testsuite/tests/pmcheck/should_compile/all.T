# Tests for pattern match checker (overlap and exhaustiveness)

# Just do the normal way...
setTestOpts(only_ways(['normal']))
incomplete_patterns = '-Wincomplete-patterns '

# Bug reports / feature requests
test('T2006', [], compile, [incomplete_patterns])
test('T2204', [], compile, [incomplete_patterns])
test('T3078', [], compile, [incomplete_patterns])
test('T322', [], compile, [incomplete_patterns])
test('T366', [], compile, [incomplete_patterns])
test('T3927a', [], compile, [incomplete_patterns])
test('T3927b', [], compile, [incomplete_patterns])
test('T3927', [], compile, [incomplete_patterns])
test('T4139', [], compile, [incomplete_patterns])
test('T6124', [], compile, [incomplete_patterns])
test('T7669a', [], compile, [incomplete_patterns])
test('T8970', [], compile, [incomplete_patterns])
test('T9951b', [], compile, [incomplete_patterns])
test('T9951', [], compile, [incomplete_patterns])
test('T10183', [], compile, [incomplete_patterns])
test('T11303', normal, compile, ['+RTS -M1G -RTS'])
test('T11276', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns+'+RTS -M1G -RTS'])
test('T11303b', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns+'+RTS -M1G -RTS'])
test('T11374', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns+'+RTS -M1G -RTS'])
test('T11822', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns])
test('T11195', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns+'-package ghc +RTS -M2G -RTS'])
test('T11503', [], compile, [incomplete_patterns])
test('T11984', normal, compile, [incomplete_patterns])
test('T14086', normal, compile, [incomplete_patterns])
test('T14098', normal, compile, [incomplete_patterns])
test('T14141', [], compile_fail, [incomplete_patterns])
test('T14813', normal, compile, [incomplete_patterns])
test('T14899', normal, compile, [incomplete_patterns])
test('T15305', normal, compile, [incomplete_patterns])
test('T15385', normal, compile, [incomplete_patterns])
test('T15450', normal, compile, [incomplete_patterns])
test('T15584', normal, compile, [incomplete_patterns])
test('T15713', normal, compile, [incomplete_patterns])
test('T15753a', normal, compile, [incomplete_patterns])
test('T15753b', normal, compile, [incomplete_patterns])
test('T15753c', normal, compile_fail, [incomplete_patterns])
test('T15753d', normal, compile_fail, [incomplete_patterns])
test('T15884', normal, compile, [incomplete_patterns])
test('T16289', normal, compile, [incomplete_patterns])
test('T17096', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns+'+RTS -M2G -RTS'])
test('T17112', normal, compile, [incomplete_patterns])
test('T17207', normal, compile, [incomplete_patterns])
test('T17207b', normal, compile, [incomplete_patterns])
test('T17208', expect_broken(17208), compile, [incomplete_patterns])
test('T17215', expect_broken(17215), compile, [incomplete_patterns])
test('T17216', expect_broken(17216), compile, [incomplete_patterns])
test('T17218', normal, compile, [incomplete_patterns])
test('T17219', expect_broken(17219), compile, [incomplete_patterns])
test('T17234', normal, compile_fail, [incomplete_patterns])
test('T17248', normal, compile_fail, [incomplete_patterns])
test('T17340', normal, compile_fail, ['-Wredundant-bang-patterns'])
test('T17357', expect_broken(17357), compile, [incomplete_patterns])
test('T17376', normal, compile, [incomplete_patterns])
test('T17378', normal, compile, [incomplete_patterns])
test('T17465', normal, compile_fail, [incomplete_patterns])
test('T17646', normal, compile_fail, [''])
test('T17703', normal, compile, [incomplete_patterns])
test('T17725', normal, compile_fail, [incomplete_patterns])
test('T17729', normal, compile, [incomplete_patterns])
test('T17783', normal, compile, [incomplete_patterns+'-Wincomplete-record-updates'])
test('T17836', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns])
test('T17836b', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns])
test('T17977', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns])
test('T17977b', collect_compiler_stats('bytes allocated',10), compile_fail, [incomplete_patterns])
test('T18049', normal, compile, [incomplete_patterns])
test('T18249', normal, compile_fail, ['-Wredundant-bang-patterns'])
test('T18273', normal, compile, [incomplete_patterns])
test('T18341', normal, compile_fail, [incomplete_patterns])
test('T18371', normal, compile, [incomplete_patterns])
test('T18371b', normal, compile, [incomplete_patterns])
test('T18478', collect_compiler_stats('bytes allocated',10), compile, [incomplete_patterns])
test('T18533', normal, compile, [incomplete_patterns])
test('T18626', normal, compile, [incomplete_patterns])
test('T18572', normal, compile_fail, [''])
test('T18609', normal, compile_fail, [incomplete_patterns])
test('T18610', normal, compile_fail, [incomplete_patterns])
test('T18670', normal, compile, [incomplete_patterns])
test('T18708', normal, compile, [incomplete_patterns])
test('T18932', normal, compile_fail, [incomplete_patterns])
# Overloaded patterns and rational pattern matching being broken.
test('T19384', expect_broken(19384), compile, [incomplete_patterns])
test('T19622', normal, compile, [incomplete_patterns])
test('T20631', normal, compile, [incomplete_patterns])
test('T20642', normal, compile, [incomplete_patterns])
test('T21360', normal, compile, [incomplete_patterns+'-Wincomplete-record-updates'])
test('T21360b', normal, compile, [incomplete_patterns+'-Wincomplete-record-updates'])
test('T23520', normal, compile, [incomplete_patterns+'-Wincomplete-record-updates'])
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
test('pmc001', [], compile, [incomplete_patterns])
test('pmc002', [], compile, [incomplete_patterns])
test('pmc003', [], compile_fail, [incomplete_patterns])
test('pmc004', [], compile_fail, [incomplete_patterns])
test('pmc005', [], compile_fail, [incomplete_patterns])
test('pmc006', [], compile, [incomplete_patterns])
test('pmc007', [], compile, [incomplete_patterns])
test('pmc008', [], compile, [incomplete_patterns])
test('pmc009', [], compile, [incomplete_patterns+'-package ghc'])
test('pmcOrPats', collect_compiler_stats('bytes allocated',10), compile_fail, [incomplete_patterns])
test('T11245', [], compile, [incomplete_patterns])
test('T11336b', [], compile, [incomplete_patterns])
test('T12949', [],  compile, [incomplete_patterns])
test('T12957', [], compile_fail, [incomplete_patterns+'-Wincomplete-record-updates'])
test('T12957a', [], compile, [incomplete_patterns+'-fdefer-type-errors -Wincomplete-record-updates'])
test('PmExprVars', [],  compile, [incomplete_patterns])
test('CyclicSubst', [],  compile, [incomplete_patterns])
test('CaseOfKnownCon', [], compile_fail, [incomplete_patterns])
test('TooManyDeltas', [], compile_fail, [incomplete_patterns+'-fmax-pmcheck-models=0'])
test('LongDistanceInfo', [], compile_fail, [incomplete_patterns])
test('LongDistanceDo', [], compile, [incomplete_patterns])
test('LongDistanceGRHS', [], compile, [incomplete_patterns])
test('T21662', [],  compile, [incomplete_patterns])
test('T19271', [],  compile, [incomplete_patterns])
test('T21761', [],  compile_fail, [incomplete_patterns])
test('T22964', [], compile, [incomplete_patterns])
test('T23445', [], compile, [incomplete_patterns])
test('T24234', [], compile_fail, [incomplete_patterns+'-Wincomplete-uni-patterns'])
test('T26400', [], compile_fail, [incomplete_patterns])
test('T26400b', [], compile, [incomplete_patterns])

# Series (inspired) by Luke Maranget

test('PmSeriesS',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('$PYTHON ./genS.py 10'),
       extra_files(['genS.py']),
     ],
     multimod_compile,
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
     multimod_compile,
     ['V', '-v0'])
test('PmSeriesG',
     [ collect_compiler_stats('bytes allocated',10),
       pre_cmd('./genG 20'),
       extra_files(['genG']),
     ],
     multimod_compile,
     ['G', '-v0'])

# EmptyCase
test('T10746', [], compile, [incomplete_patterns])
test('EmptyCase001', [], compile, [incomplete_patterns])
test('EmptyCase002', [], compile, [incomplete_patterns])
test('EmptyCase003', [], compile, [incomplete_patterns])
test('EmptyCase004', [], compile, [incomplete_patterns])
test('EmptyCase005', [], compile, [incomplete_patterns])
test('EmptyCase006', [],  compile, [incomplete_patterns])
test('EmptyCase007', [],  compile, [incomplete_patterns])
test('EmptyCase008', [],  compile, [incomplete_patterns])
test('EmptyCase009', [],  compile, [incomplete_patterns])
test('EmptyCase010', [],  compile, [incomplete_patterns])
test('DsIncompleteRecSel1', normal, compile, ['-Wincomplete-record-selectors'])
test('DsIncompleteRecSel2', normal, compile, ['-Wincomplete-record-selectors'])
test('DsIncompleteRecSel3', [collect_compiler_stats('bytes allocated', 10)], compile, ['-Wincomplete-record-selectors'])
test('T25749', normal, compile, ['-Wincomplete-record-selectors'])
test('DoubleMatch', normal, compile, [incomplete_patterns])
test('T24817', normal, compile, [incomplete_patterns])
test('T24824', normal, compile, ['-package ghc -Wincomplete-record-selectors'])
test('T24891', normal, compile, ['-Wincomplete-record-selectors'])
test('T25257', normal, compile, [incomplete_patterns])
test('T24845', [], compile, [incomplete_patterns])
test('T22652', [], compile, [incomplete_patterns])
test('T22652a', [], compile, [incomplete_patterns])
test('T24867', [], compile_fail, [incomplete_patterns])
test('T27360', normal, compile, [incomplete_patterns + '-g3'])
