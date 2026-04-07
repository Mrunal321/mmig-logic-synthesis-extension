proc collect_verilog_files {dir} {
  set files {}
  foreach item [lsort [glob -nocomplain -directory $dir *]] {
    if {[file isdirectory $item]} {
      set nested [collect_verilog_files $item]
      if {[llength $nested] > 0} {
        set files [concat $files $nested]
      }
    } elseif {[string match "*.v" $item]} {
      lappend files $item
    }
  }
  return $files
}

if { $argc < 4 } {
  puts stderr "usage: vivado -mode batch -source run_nonproject.tcl -tclargs <src_dir> <top> <part> <out_dir> ?synth_design opts...?"
  exit 1
}

set src_dir [file normalize [lindex $argv 0]]
set top     [lindex $argv 1]
set part    [lindex $argv 2]
set out_dir [file normalize [lindex $argv 3]]
set synth_opts [lrange $argv 4 end]

file mkdir $out_dir

set files [collect_verilog_files $src_dir]
if {[llength $files] == 0} {
  puts stderr "No Verilog files found in $src_dir"
  exit 2
}

create_project -in_memory -part $part

foreach f $files {
  read_verilog $f
}

set synth_cmd [concat [list synth_design -top $top -part $part] $synth_opts]
puts "Running: $synth_cmd"
eval $synth_cmd

report_utilization -file [file join $out_dir synth_utilization.rpt]

opt_design
place_design
phys_opt_design
route_design

report_utilization    -file [file join $out_dir impl_utilization.rpt]
report_power          -file [file join $out_dir power_routed.rpt]
report_timing_summary -max_paths 50 -file [file join $out_dir timing_summary_routed.rpt]
report_timing -from [all_inputs] -to [all_outputs] -max_paths 50 -file [file join $out_dir timing_paths.rpt]

exit 0
