# AUTHOR:
# VERSION: 2.3
# PURPOSE: My simple program for test CPU and RAM usage. For testing and benchmarking purposes only!
# CRON: 

require 'optparse'

options = {}
OptionParser.new do |opts|
  opts.banner = "Usage: resource_burner.rb [options]"
  opts.on("-t SECONDS", "--time SECONDS", Integer, "duration of the program in seconds") do |t|
    options[:time] = t
  end
end.parse!

ram_target = 0.6
cpu_target = 0.6

def consume_ram
  gb = []
  loop do
    1024.times do |i|
      gb[i] = "#{(i+1).to_s * (1024 * 1024)}"
    end
    if GC.count > (ram_target * 1024 * 1024)
      gb = nil
      GC.start
      used_gb = GC.count / (1024 * 1024).to_f
      puts "Using #{format('%.2f', used_gb)} GB of RAM"
      break
    end
  end
end

def cpu_time
  start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  total_time = 0
  total_ticks = 0
  loop do
    break if Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time >= 1
    t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    1000000.times do |i|
      Math.sqrt(i)
    end
    t2 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    total_time += t2 - t1
    total_ticks += 1
  end
  return total_time / total_ticks
end

def consume_cpu
  start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  loop do
    if (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) > 0.01
      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end
    if (1 - cpu_time) > cpu_target
      puts "Used #{(1 - cpu_time) * 100.floor}% CPU"
      break
    end
  end
end

duration = options[:time]
start_time = Time.now.to_i
loop do
  consume_ram
  consume_cpu
  if duration && Time.now.to_i - start_time >= duration
    break
  end
end
