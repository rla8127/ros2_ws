"""Gazebo Fortress diff_drive world + ros_gz bridge + ROS 2 cmd_vel driver.

ros2 launch gz_sim_check diff_drive_sim.launch.py [rviz:=true] [drive:=true]
"""
import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, ExecuteProcess, IncludeLaunchDescription
from launch.conditions import IfCondition
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


def generate_launch_description():
    gz_sim = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(os.path.join(
            get_package_share_directory('ros_gz_sim'), 'launch', 'gz_sim.launch.py')),
        launch_arguments={'gz_args': '-r diff_drive.sdf'}.items())

    bridge = Node(
        package='ros_gz_bridge', executable='parameter_bridge', output='screen',
        arguments=[
            '/clock@rosgraph_msgs/msg/Clock[ignition.msgs.Clock',
            '/model/vehicle_blue/cmd_vel@geometry_msgs/msg/Twist]ignition.msgs.Twist',
            '/model/vehicle_blue/odometry@nav_msgs/msg/Odometry[ignition.msgs.Odometry',
        ])

    # Drive the blue robot in a circle from ROS 2 (proves ROS -> Gazebo direction).
    driver = ExecuteProcess(
        condition=IfCondition(LaunchConfiguration('drive')),
        cmd=['ros2', 'topic', 'pub', '-r', '10', '/model/vehicle_blue/cmd_vel',
             'geometry_msgs/msg/Twist',
             '{linear: {x: 1.0}, angular: {z: 0.5}}'],
        output='log')

    rviz = Node(
        package='rviz2', executable='rviz2', condition=IfCondition(LaunchConfiguration('rviz')),
        arguments=['-f', 'vehicle_blue/odom'])

    return LaunchDescription([
        DeclareLaunchArgument('rviz', default_value='false'),
        DeclareLaunchArgument('drive', default_value='true'),
        gz_sim, bridge, driver, rviz,
    ])
